import asyncio
import re
import time
from calendar import monthrange
from collections import OrderedDict
from datetime import date

import httpx

from app.modules.hijri.schemas import HijriCalendar, HijriDay

URL = "https://api.aladhan.com/v1/gToHCalendar/{month}/{year}"
CACHE_MAX = 48
CACHE_TTL = 7 * 24 * 3600
_DIGITS = re.compile(r"\d{1,4}")


class HijriUnavailable(Exception):
    """AlAdhan cannot be reached right now."""


class InvalidHijri(Exception):
    """AlAdhan answered with data that failed validation."""


def _number(value: object, low: int, high: int) -> int:
    # AlAdhan sends numbers as strings (day, year) or ints (month number).
    if isinstance(value, bool) or not isinstance(value, (int, str)):
        raise InvalidHijri()
    if isinstance(value, str) and not _DIGITS.fullmatch(value):
        raise InvalidHijri()
    number = int(value)
    if not low <= number <= high:
        raise InvalidHijri()
    return number


def _normalize(payload: object, year: int, month: int) -> HijriCalendar:
    """Strictly validate the AlAdhan payload and keep only the fields we need."""
    try:
        if not isinstance(payload, dict) or payload.get("code") != 200:
            raise InvalidHijri()
        records = payload["data"]
        if not isinstance(records, list):
            raise InvalidHijri()
        days: list[HijriDay] = []
        for record in records:
            greg = record["gregorian"]["date"]
            hijri = record["hijri"]
            if not isinstance(greg, str) or not re.fullmatch(
                r"\d{2}-\d{2}-\d{4}", greg
            ):
                raise InvalidHijri()
            d, m, y = (int(part) for part in greg.split("-"))
            days.append(
                HijriDay(
                    date=date(y, m, d).isoformat(),
                    hijri_day=_number(hijri["day"], 1, 30),
                    hijri_month=_number(hijri["month"]["number"], 1, 12),
                    hijri_year=_number(hijri["year"], 1, 3000),
                )
            )
    except (KeyError, TypeError, ValueError):
        raise InvalidHijri() from None
    # Every day of the requested month must be present exactly once, in order.
    expected = [
        date(year, month, d).isoformat()
        for d in range(1, monthrange(year, month)[1] + 1)
    ]
    if [d.date for d in days] != expected:
        raise InvalidHijri()
    return HijriCalendar(year=year, month=month, days=days)


class HijriService:
    def __init__(self, client: httpx.AsyncClient) -> None:
        self._client = client
        # shortcut: per-process cache, lost on restart; use Redis if scaled out.
        self._cache: OrderedDict[tuple[int, int], tuple[float, HijriCalendar]] = (
            OrderedDict()
        )

    async def _fetch(self, year: int, month: int) -> object:
        for attempt in range(2):  # one retry at most
            try:
                async with asyncio.timeout(6):
                    response = await self._client.get(
                        URL.format(month=month, year=year),
                        params={"calendarMethod": "UAQ"},
                        timeout=5.0,
                    )
                if response.status_code >= 500 or response.status_code == 429:
                    raise httpx.HTTPError("transient")
                if response.status_code >= 400:
                    raise HijriUnavailable()
                if len(response.content) > 500_000:
                    raise InvalidHijri()
                return response.json()
            except HijriUnavailable:
                raise
            except (TimeoutError, httpx.HTTPError):
                if attempt == 1:
                    raise HijriUnavailable() from None
            except ValueError:
                raise InvalidHijri() from None
        raise HijriUnavailable()

    async def calendar(self, year: int, month: int) -> HijriCalendar:
        key = (year, month)
        hit = self._cache.get(key)
        if hit and time.monotonic() - hit[0] < CACHE_TTL:
            return hit[1]
        result = _normalize(await self._fetch(year, month), year, month)
        self._cache[key] = (time.monotonic(), result)
        self._cache.move_to_end(key)
        while len(self._cache) > CACHE_MAX:
            self._cache.popitem(last=False)
        return result
