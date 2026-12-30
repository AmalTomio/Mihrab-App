import asyncio
from calendar import isleap
from collections import OrderedDict
from datetime import UTC, datetime, timedelta
from typing import Protocol
from zoneinfo import ZoneInfo

from pydantic import ValidationError

from app.modules.locations.exceptions import (
    InvalidLocationProviderResponseError,
    LocationProviderUnavailableError,
)
from app.modules.locations.service import LocationService
from app.modules.timetables.providers import (
    InvalidTimetable,
    TimetableNotPublished,
    TimetableProvider,
    TimetableUnavailable,
)
from app.modules.timetables.schemas import (
    TIMEZONES,
    AnnualTimetable,
    Country,
    ProviderName,
)

CACHE_AGE = timedelta(hours=24)
MAX_MISSING_SCOPES = 512
Scope = tuple[Country, str | None, int]


class TimetableStore(Protocol):
    async def read(
        self,
        provider: ProviderName,
        region_key: str,
        year: int,
    ) -> AnnualTimetable | None: ...

    async def save(self, snapshot: AnnualTimetable) -> bool: ...


class TimetableService:
    def __init__(
        self,
        store: TimetableStore,
        locations: LocationService,
        malaysia: TimetableProvider,
        singapore: TimetableProvider,
    ) -> None:
        self._store = store
        self._locations = locations
        self._providers = {"MY": malaysia, "SG": singapore}
        # A fixed set of locks bounds memory and coalesces refreshes for the same scope.
        self._locks = [asyncio.Lock() for _ in range(32)]
        self._missing: OrderedDict[Scope, datetime] = OrderedDict()

    async def calendar(
        self,
        country: Country,
        zone: str | None,
        year: int,
    ) -> AnnualTimetable:
        provider = self._providers[country]
        current_year = datetime.now(ZoneInfo(TIMEZONES[country])).year
        if not current_year - 1 <= year <= current_year + 1:
            raise TimetableNotPublished()
        # Selangor retired its three legacy zones on 1 January 2027.
        # Stop before reading cache so a legacy area cannot inherit a new district's times.
        if country == "MY" and year >= 2027 and zone in {"SGR01", "SGR02", "SGR03"}:
            raise TimetableNotPublished()
        scope = (country, zone, year)
        region = zone or country
        cached = await self._store.read(provider.name, region, year)
        if cached is not None and datetime.now(UTC) - cached.fetched_at < CACHE_AGE:
            return cached
        try:
            async with asyncio.timeout(24), self._locks[hash(scope) % len(self._locks)]:
                # Another request may have completed the refresh while this request waited.
                cached = await self._store.read(provider.name, region, year)
                started_at = datetime.now(UTC)
                if cached is not None and started_at - cached.fetched_at < CACHE_AGE:
                    return cached
                missing_at = self._missing.get(scope)
                if missing_at is not None and started_at - missing_at < CACHE_AGE:
                    raise TimetableNotPublished()
                try:
                    if country == "MY":
                        catalog = await self._locations.get_prayer_zones(country)
                        if not any(item.zone_code == zone for item in catalog.zones):
                            raise TimetableNotPublished()
                    result = await provider.download(year, zone)
                except TimetableNotPublished:
                    self._missing[scope] = started_at
                    self._missing.move_to_end(scope)
                    if len(self._missing) > MAX_MISSING_SCOPES:
                        self._missing.popitem(last=False)
                    raise
                try:
                    snapshot = AnnualTimetable(
                        country_code=country,
                        zone_code=zone,
                        timezone=TIMEZONES[country],
                        year=year,
                        provider=provider.name,
                        authority=provider.authority,
                        source_url=result.source_url,
                        fetched_at=started_at,
                        complete=len(result.days) == 365 + isleap(year),
                        days=result.days,
                    )
                except ValidationError:
                    raise InvalidTimetable() from None
                if await self._store.save(snapshot):
                    return snapshot
                saved = await self._store.read(provider.name, region, year)
                if saved is not None:
                    return saved.model_copy(
                        update={
                            "stale": datetime.now(UTC) - saved.fetched_at >= CACHE_AGE
                        }
                    )
                raise TimetableUnavailable()
        except TimetableNotPublished:
            if cached is None:
                raise
            return cached.model_copy(update={"stale": True})
        except (TimetableUnavailable, LocationProviderUnavailableError, TimeoutError):
            if cached is None:
                raise TimetableUnavailable() from None
            return cached.model_copy(update={"stale": True})
        except (InvalidTimetable, InvalidLocationProviderResponseError):
            if cached is None:
                raise InvalidTimetable() from None
            return cached.model_copy(update={"stale": True})
