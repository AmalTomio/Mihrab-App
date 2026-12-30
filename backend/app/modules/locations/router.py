from functools import lru_cache
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query

from app.api.private_request import PrivateRequestRoute
from app.modules.locations.exceptions import (
    InvalidLocationProviderResponseError,
    LocationProviderUnavailableError,
)
from app.modules.locations.providers.waktu_solat import (
    WaktuSolatProvider,
)
from app.modules.locations.schemas import (
    LocationResolveRequest,
    LocationResolveResponse,
    PrayerZoneListResponse,
)
from app.modules.locations.service import LocationService

# Group all location-related API endpoints together.
router = APIRouter(tags=["Locations"], route_class=PrivateRequestRoute)


# Create one shared location service for this backend process.
# Reusing it allows our prayer zone cache to work across requests.
@lru_cache(maxsize=1)
def get_location_service() -> LocationService:
    return LocationService(
        malaysia_provider=WaktuSolatProvider(),
    )


# Let FastAPI automatically supply the location service.
LocationServiceDependency = Annotated[
    LocationService,
    Depends(get_location_service),
]


# Convert provider errors into safe HTTP responses.
# Do not send private technical details to the mobile app.
def provider_http_error(
    error: Exception,
) -> HTTPException:
    if isinstance(
        error,
        LocationProviderUnavailableError,
    ):
        return HTTPException(
            status_code=503,
            detail="Location provider temporarily unavailable.",
        )

    return HTTPException(
        status_code=502,
        detail="Invalid response from location provider.",
    )


# Return the current prayer zone catalogue.
@router.get(
    "/prayer-zones",
    response_model=PrayerZoneListResponse,
    summary="List current prayer zones",
)
async def list_prayer_zones(
    service: LocationServiceDependency,
    country_code: Annotated[
        str,
        Query(pattern=r"^[A-Za-z]{2}$"),
    ],
) -> PrayerZoneListResponse:
    try:
        return await service.get_prayer_zones(
            country_code=country_code,
        )

    except (
        LocationProviderUnavailableError,
        InvalidLocationProviderResponseError,
    ) as error:
        raise provider_http_error(error) from None


# Find a prayer zone using the user's GPS coordinates.
#
# We use POST so coordinates are placed in the request body
# rather than in our API's access-log URL.
@router.post(
    "/locations/resolve",
    response_model=LocationResolveResponse,
    summary="Resolve prayer zone from coordinates",
)
async def resolve_location(
    request: LocationResolveRequest,
    service: LocationServiceDependency,
) -> LocationResolveResponse:
    try:
        return await service.resolve_location(request)

    except (
        LocationProviderUnavailableError,
        InvalidLocationProviderResponseError,
    ) as error:
        raise provider_http_error(error) from None
