import re

from app.modules.locations.providers.base import LocationProvider
from app.modules.locations.schemas import (
    LocationResolveRequest,
    LocationResolveResponse,
    PrayerZoneListResponse,
)

SINGAPORE_TIMEZONE = "Asia/Singapore"
SINGAPORE_PROVIDER = "muis_data_gov_sg"
# A wide fix can cover multiple zones. Ask the user to select one in that case.
MAX_AUTOMATIC_ACCURACY_METERS = 500


def _region_key(value: str) -> str:
    name = re.sub(
        r"^(?:federal territory of|wilayah persekutuan|w[.]?\s*p[.]?)\s+",
        "",
        value.casefold().strip(),
    )
    return re.sub(r"[^\w]", "", name)


# This service decides which location provider Mihrab should use.
class LocationService:
    def __init__(
        self,
        malaysia_provider: LocationProvider,
    ) -> None:
        # Remember the provider responsible for Malaysian prayer zones.
        self._malaysia_provider = malaysia_provider

    # Find the prayer zone catalogue for a requested country.
    async def get_prayer_zones(
        self,
        country_code: str,
    ) -> PrayerZoneListResponse:
        normalized_country = country_code.strip().upper()

        if normalized_country == "MY":
            return await self._malaysia_provider.get_prayer_zones()

        if normalized_country == "SG":
            return PrayerZoneListResponse(
                country_code="SG",
                coverage="available",
                total=0,
                zones=(),
                provider=SINGAPORE_PROVIDER,
            )

        # Other countries may use different prayer time systems.
        # Never give them Malaysian prayer zone information.
        return PrayerZoneListResponse(
            country_code=normalized_country,
            coverage="unsupported",
            total=0,
            zones=(),
        )

    # Resolve the prayer zone for the supplied location.
    async def resolve_location(
        self,
        request: LocationResolveRequest,
    ) -> LocationResolveResponse:
        country = request.country_code
        if country not in {"MY", "SG"}:
            return LocationResolveResponse(country_code=country, status="unsupported")

        unresolved = LocationResolveResponse(country_code=country, status="unresolved")
        if (
            request.is_precise is False
            or request.border_ambiguous
            or (
                request.accuracy_meters is not None
                and request.accuracy_meters > MAX_AUTOMATIC_ACCURACY_METERS
            )
        ):
            return unresolved

        if country == "SG":
            return LocationResolveResponse(
                country_code=country,
                status="resolved",
                region="Singapore",
                timezone=SINGAPORE_TIMEZONE,
                provider=SINGAPORE_PROVIDER,
            )

        resolved = await self._malaysia_provider.resolve_location(
            latitude=request.latitude,
            longitude=request.longitude,
        )
        if request.region and resolved.region:
            region = _region_key(request.region)
            # The geocoder may include the district after the federal territory name.
            matches = {
                _region_key(resolved.region),
                _region_key(resolved.region_code or ""),
            }
            if resolved.district:
                matches.add(_region_key(resolved.district))
            if region not in matches:
                return unresolved
        return resolved
