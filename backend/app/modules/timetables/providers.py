import asyncio
import json
import re
from calendar import isleap
from datetime import date, datetime
from typing import NamedTuple, Protocol
from zoneinfo import ZoneInfo

import httpx
from pydantic import BaseModel, ConfigDict, Field, ValidationError

from app.modules.locations.providers.waktu_solat import BASE_URL
from app.modules.timetables.schemas import Authority, ProviderName, TimetableDay

MUIS_METADATA = (
    "https://api-production.data.gov.sg/v2/public/api/collections/2312/metadata"
)
MUIS_DATASTORE = "https://data.gov.sg/api/action/datastore_search"
MUIS_CONSOLIDATED = "d_a6a206cba471fe04b62dd886ef5eaf22"
# These published IDs let future-year discovery skip the known historical annual sets.
MUIS_2026 = "d_d441e7242e78efc566024dd5b0d9829c"
# MUIS published this annual dataset outside collection 2312.
MUIS_2027 = "d_834d4037a006fcf90d5793012bf67ba9"
MUIS_DATASET_ID = re.compile(r"d_[0-9a-f]{32}")
MALAYSIA_TZ = ZoneInfo("Asia/Kuala_Lumpur")


class TimetableUnavailable(Exception):
    """The provider cannot be contacted or has asked us to wait."""


class InvalidTimetable(Exception):
    """The external response could not be validated safely."""


class TimetableNotPublished(Exception):
    """No official, applicable schedule was located for this scope."""


class PublishedSchedule(NamedTuple):
    source_url: str
    days: tuple[TimetableDay, ...]


class TimetableProvider(Protocol):
    name: ProviderName
    authority: Authority

    async def download(self, year: int, zone: str | None) -> PublishedSchedule: ...


async def _json(
    client: httpx.AsyncClient,
    url: str,
    params: dict[str, str | int] | None = None,
    *,
    allow_missing: bool = False,
) -> object:
    try:
        async with (
            asyncio.timeout(5),
            client.stream("GET", url, params=params) as response,
        ):
            if response.status_code == 404 and allow_missing:
                return None
            response.raise_for_status()
            body = bytearray()
            async for chunk in response.aiter_bytes():
                body.extend(chunk)
                if len(body) > 500_000:
                    raise InvalidTimetable()
        return json.loads(body)
    except (TimeoutError, httpx.RequestError):
        raise TimetableUnavailable() from None
    except httpx.HTTPStatusError as error:
        if (
            error.response.status_code in {403, 429}
            or error.response.status_code >= 500
        ):
            raise TimetableUnavailable() from None
        raise InvalidTimetable() from None
    except (ValueError, UnicodeError):
        raise InvalidTimetable() from None


class _WaktuRow(BaseModel):
    model_config = ConfigDict(strict=True)
    day: int = Field(ge=1, le=31)
    hijri: str | None = None
    fajr: int
    syuruk: int | None = None
    dhuhr: int
    asr: int
    maghrib: int
    isha: int
    imsak: int | None = None
    dhuha: int | None = None


class _WaktuMonth(BaseModel):
    model_config = ConfigDict(strict=True)
    zone: str
    year: int
    month_number: int
    prayers: list[_WaktuRow] = Field(max_length=31)


def _clock_from_epoch(value: int | None, expected: date) -> str | None:
    if value is None:
        return None
    local = datetime.fromtimestamp(value, MALAYSIA_TZ)
    if local.date() != expected:
        raise ValueError("The timestamp falls outside its advertised local date.")
    return local.strftime("%H:%M:%S")


class WaktuTimetableProvider:
    name: ProviderName = "waktu_solat"
    authority: Authority = "JAKIM"

    def __init__(self, client: httpx.AsyncClient, concurrency: int = 4) -> None:
        self._client = client
        self._slots = asyncio.Semaphore(concurrency)

    async def _month(self, year: int, month: int, zone: str) -> list[TimetableDay]:
        async with self._slots:
            payload = await _json(
                self._client,
                f"{BASE_URL}/v2/solat/{zone}",
                {"year": year, "month": month},
                allow_missing=True,
            )
        if payload is None:
            return []
        try:
            result = _WaktuMonth.model_validate(payload)
            if (result.zone, result.year, result.month_number) != (zone, year, month):
                raise ValueError("The provider returned a different timetable.")
            days = []
            for record in result.prayers:
                expected = date(year, month, record.day)
                values = {
                    local: _clock_from_epoch(getattr(record, upstream), expected)
                    for local, upstream in (
                        ("fajr", "fajr"),
                        ("sunrise", "syuruk"),
                        ("dhuhr", "dhuhr"),
                        ("asr", "asr"),
                        ("maghrib", "maghrib"),
                        ("isha", "isha"),
                        ("imsak", "imsak"),
                        ("dhuha", "dhuha"),
                    )
                }
                days.append(
                    TimetableDay.model_validate(
                        {
                            **values,
                            "date": expected,
                            "hijri_date": record.hijri,
                        }
                    )
                )
            return days
        except (ValidationError, ValueError, OverflowError, OSError):
            raise InvalidTimetable() from None

    async def download(self, year: int, zone: str | None) -> PublishedSchedule:
        if zone is None:
            raise TimetableNotPublished()
        tasks = [
            asyncio.create_task(self._month(year, month, zone))
            for month in range(1, 13)
        ]
        try:
            months = await asyncio.gather(*tasks)
        finally:
            for task in tasks:
                if not task.done():
                    task.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
        days = [day for month in months for day in month]
        if not days:
            raise TimetableNotPublished()
        return PublishedSchedule(
            "https://www.e-solat.gov.my/",
            tuple(sorted(days, key=lambda day: day.date)),
        )


class _MuisCollection(BaseModel):
    collectionId: str
    managedBy: str
    childDatasets: list[str] = Field(max_length=100)


class _MuisCollectionData(BaseModel):
    collectionMetadata: _MuisCollection


class _MuisCollectionResponse(BaseModel):
    code: int
    data: _MuisCollectionData


class _MuisRecord(BaseModel):
    model_config = ConfigDict(strict=True)
    Date: str
    Subuh: str
    Syuruk: str
    Zohor: str
    Asar: str
    Maghrib: str
    Isyak: str


class _MuisResult(BaseModel):
    resource_id: str
    total: int = Field(ge=0, le=366)
    records: list[_MuisRecord] = Field(max_length=366)


class _MuisResponse(BaseModel):
    success: bool
    result: _MuisResult


def _clock_from_csv(value: str) -> str:
    if re.fullmatch(r"[0-9]{2}:[0-9]{2}", value):
        return value + ":00"
    return value


class MuisTimetableProvider:
    name: ProviderName = "muis_data_gov_sg"
    authority: Authority = "MUIS"

    def __init__(self, client: httpx.AsyncClient) -> None:
        self._client = client
        self._lock = asyncio.Lock()
        self._next_search = 0.0

    async def _rows(self, dataset: str, year: int) -> tuple[TimetableDay, ...]:
        # The public data.gov.sg service permits four datastore searches per ten seconds.
        async with self._lock:
            now = asyncio.get_running_loop().time()
            await asyncio.sleep(max(0.0, self._next_search - now))
            self._next_search = asyncio.get_running_loop().time() + 2.6
            payload = await _json(
                self._client,
                MUIS_DATASTORE,
                {
                    "resource_id": dataset,
                    "q": json.dumps({"Date": str(year)}),
                    "limit": 366,
                },
            )
        response = _MuisResponse.model_validate(payload)
        result = response.result
        if (
            not response.success
            or result.resource_id != dataset
            or result.total != len(result.records)
        ):
            raise InvalidTimetable()
        days = []
        for record in result.records:
            day = date.fromisoformat(record.Date)
            if record.Date != day.isoformat() or day.year != year:
                raise InvalidTimetable()
            days.append(
                TimetableDay(
                    date=day,
                    fajr=_clock_from_csv(record.Subuh),
                    sunrise=_clock_from_csv(record.Syuruk),
                    dhuhr=_clock_from_csv(record.Zohor),
                    asr=_clock_from_csv(record.Asar),
                    maghrib=_clock_from_csv(record.Maghrib),
                    isha=_clock_from_csv(record.Isyak),
                )
            )
        return tuple(sorted(days, key=lambda item: item.date))

    async def download(self, year: int, zone: str | None) -> PublishedSchedule:
        # The publisher confirms 24-hour time from 2026. Earlier CSVs omit AM/PM.
        if zone is not None or year < 2026:
            raise TimetableNotPublished()
        try:
            if year == 2027:
                days = await self._rows(MUIS_2027, year)
                if days:
                    return PublishedSchedule(
                        f"https://data.gov.sg/datasets/{MUIS_2027}/view", days
                    )
            metadata = _MuisCollectionResponse.model_validate(
                await _json(self._client, MUIS_METADATA)
            )
            collection = metadata.data.collectionMetadata
            if (
                metadata.code != 0
                or collection.collectionId != "2312"
                or collection.managedBy != "Majlis Ugama Islam Singapura"
            ):
                raise InvalidTimetable()
            ids = list(dict.fromkeys(collection.childDatasets))
            if not ids or any(MUIS_DATASET_ID.fullmatch(item) is None for item in ids):
                raise InvalidTimetable()
            preferred = (
                (MUIS_2026, MUIS_CONSOLIDATED) if year == 2026 else (MUIS_CONSOLIDATED,)
            )
            other = list(
                reversed(
                    [
                        item
                        for item in ids
                        if item not in preferred and item != MUIS_2026
                    ]
                )
            )
            candidates = [item for item in preferred if item in ids] + other
            best: PublishedSchedule | None = None
            for dataset in candidates[:4]:
                days = await self._rows(dataset, year)
                if days and (best is None or len(days) > len(best.days)):
                    best = PublishedSchedule(
                        f"https://data.gov.sg/datasets/{dataset}/view", days
                    )
                if len(days) == 365 + isleap(year):
                    break
        except (ValidationError, ValueError):
            raise InvalidTimetable() from None
        if best is None:
            raise TimetableNotPublished()
        return best
