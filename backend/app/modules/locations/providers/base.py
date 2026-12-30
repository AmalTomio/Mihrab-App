from typing import Protocol

from app.modules.locations.schemas import (
    LocationResolveResponse,
    PrayerZoneListResponse,
)


# This interface describes what every location provider
# must be able to do.
#
# Think of it as a checklist that different providers
# must follow to work with Mihrab.
class LocationProvider(Protocol):
    async def get_prayer_zones(
        self,
    ) -> PrayerZoneListResponse: ...

    async def resolve_location(
        self,
        latitude: float,
        longitude: float,
    ) -> LocationResolveResponse: ...
