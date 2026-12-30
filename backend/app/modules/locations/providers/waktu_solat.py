import asyncio
from datetime import UTC, datetime
from time import monotonic

import httpx
from pydantic import TypeAdapter, ValidationError

from app.modules.locations.exceptions import (
    InvalidLocationProviderResponseError,
    LocationProviderUnavailableError,
)
from app.modules.locations.schemas import (
    LocationResolveResponse,
    PrayerZoneListResponse,
    PrayerZoneResponse,
    WaktuSolatLocationPayload,
    WaktuSolatZonePayload,
)

# Store the provider's website address in one place.
BASE_URL = "https://api.waktusolat.app"

# Give the external service up to 10 seconds
# for each HTTP timeout phase.
REQUEST_TIMEOUT_SECONDS = 10.0

# Keep the prayer zone catalogue for 24 hours.
# This avoids asking the external service for the same list repeatedly.
CATALOG_CACHE_SECONDS = 24 * 60 * 60
CATALOG_REFRESH_COOLDOWN_SECONDS = 60

PROVIDER_NAME = "waktu_solat"

# Malaysia currently uses one national timezone.
MALAYSIA_TIMEZONE = "Asia/Kuala_Lumpur"


# This class communicates with the Waktu Solat API.
class WaktuSolatProvider:
    def __init__(
        self,
        transport: httpx.AsyncBaseTransport | None = None,
    ) -> None:
        # The transport lets our tests provide pretend API answers.
        # Normal application requests use the real internet connection.
        self._transport = transport

        # Start without any stored prayer zone information.
        self._cached_catalog: PrayerZoneListResponse | None = None

        # Remember when the cached information should expire.
        self._cache_expires_at = 0.0

        # Only allow one request to refresh the catalogue at a time.
        self._cache_lock = asyncio.Lock()

    # Send an HTTP request and return the provider's JSON answer.
    async def _get_json(self, path: str) -> object:
        try:
            # Open an HTTP client and automatically close it
            # after receiving the answer.
            async with httpx.AsyncClient(
                base_url=BASE_URL,
                timeout=REQUEST_TIMEOUT_SECONDS,
                transport=self._transport,
                follow_redirects=False,
                headers={
                    "Accept": "application/json",
                    "User-Agent": "Mihrab-Backend/0.1.0",
                },
            ) as client:
                # Add an overall deadline so a very slow response
                # cannot keep our application waiting indefinitely.
                async with asyncio.timeout(REQUEST_TIMEOUT_SECONDS):
                    response = await client.get(path)

                    # Reject unsuccessful HTTP responses.
                    response.raise_for_status()

                    # Return the information as a Python object.
                    payload: object = response.json()
                    return payload

        # Handle slow or unreachable external services.
        except (httpx.RequestError, TimeoutError):
            raise LocationProviderUnavailableError(
                "The location provider could not be reached."
            ) from None

        # Handle external HTTP errors.
        except httpx.HTTPStatusError as error:
            status_code = error.response.status_code

            # A busy or temporarily broken provider is unavailable.
            if status_code == 429 or status_code >= 500:
                raise LocationProviderUnavailableError(
                    "The location provider is temporarily unavailable."
                ) from None

            # Do not guess what undocumented error responses mean.
            raise InvalidLocationProviderResponseError(
                "The location provider rejected the request."
            ) from None

        # The service answered, but its information was not valid JSON.
        except ValueError:
            raise InvalidLocationProviderResponseError(
                "The location provider returned invalid JSON."
            ) from None

    # Download and validate the latest prayer zone catalogue.
    async def _download_catalog(self) -> PrayerZoneListResponse:
        payload = await self._get_json("/zones")

        try:
            # Make sure every item has a valid zone code,
            # state name and area description.
            adapter = TypeAdapter(list[WaktuSolatZonePayload])
            external_zones = adapter.validate_python(payload)

        except ValidationError:
            raise InvalidLocationProviderResponseError(
                "Invalid prayer zone catalogue."
            ) from None

        # An empty list is unexpected for the Malaysian provider.
        if not external_zones:
            raise InvalidLocationProviderResponseError(
                "The prayer zone catalogue is empty."
            )

        # Each zone should have its own unique code.
        zone_codes = {item.jakimCode for item in external_zones}

        if len(zone_codes) != len(external_zones):
            raise InvalidLocationProviderResponseError("Duplicate prayer zone codes.")

        # Translate the external information into Mihrab's format.
        zones = tuple(
            PrayerZoneResponse(
                country_code="MY",
                zone_code=item.jakimCode,
                region=item.negeri,
                area_description=item.daerah,
                timezone=MALAYSIA_TIMEZONE,
            )
            for item in external_zones
        )

        # Record when we successfully downloaded the information.
        return PrayerZoneListResponse(
            country_code="MY",
            coverage="available",
            total=len(zones),
            provider=PROVIDER_NAME,
            fetched_at=datetime.now(UTC),
            zones=zones,
        )

    # Return the catalogue without repeatedly calling the internet.
    async def get_prayer_zones(
        self,
    ) -> PrayerZoneListResponse:
        # Use our saved information if it has not expired.
        if self._cached_catalog is not None and monotonic() < self._cache_expires_at:
            return self._cached_catalog

        return await self._refresh_catalog()

    async def _refresh_catalog(
        self, *, missing_zone_catalog: PrayerZoneListResponse | None = None
    ) -> PrayerZoneListResponse:
        # Prevent several requests from downloading the same data.
        async with self._cache_lock:
            now = monotonic()
            force_refresh = (
                self._cached_catalog is missing_zone_catalog
                and now
                >= self._cache_expires_at
                - CATALOG_CACHE_SECONDS
                + CATALOG_REFRESH_COOLDOWN_SECONDS
            )
            # Another request may have refreshed the cache
            # while this request was waiting.
            if (
                self._cached_catalog is not None
                and now < self._cache_expires_at
                and not force_refresh
            ):
                return self._cached_catalog

            # Download fresh information from the external API.
            catalog = await self._download_catalog()

            # Only save information after validation succeeds.
            self._cached_catalog = catalog

            # Remember when we need to refresh it again.
            self._cache_expires_at = monotonic() + CATALOG_CACHE_SECONDS

            return catalog

    # Find a Malaysian prayer zone using GPS coordinates.
    async def resolve_location(
        self,
        latitude: float,
        longitude: float,
    ) -> LocationResolveResponse:
        # Send the coordinates to the external location service.
        # We do not save these coordinates in our database.
        payload = await self._get_json(f"/zones/{latitude}/{longitude}")

        try:
            # Check whether the answer contains valid information.
            location = WaktuSolatLocationPayload.model_validate(payload)

        except ValidationError:
            raise InvalidLocationProviderResponseError(
                "Invalid location response."
            ) from None

        # Download or reuse the catalogue to find the full region name.
        catalog = await self.get_prayer_zones()

        matching_zone = next(
            (zone for zone in catalog.zones if zone.zone_code == location.zone),
            None,
        )

        if matching_zone is None:
            # A provider may roll out a new zone between catalogue refreshes.
            catalog = await self._refresh_catalog(missing_zone_catalog=catalog)
            matching_zone = next(
                (zone for zone in catalog.zones if zone.zone_code == location.zone),
                None,
            )
        if matching_zone is None:
            return LocationResolveResponse(country_code="MY", status="unresolved")

        # Return the normalized information to our mobile app.
        return LocationResolveResponse(
            country_code="MY",
            status="resolved",
            region=matching_zone.region,
            region_code=location.state,
            district=location.district,
            zone_code=matching_zone.zone_code,
            timezone=matching_zone.timezone,
            provider=PROVIDER_NAME,
        )
