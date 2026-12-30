from typing import Annotated, cast

from fastapi import APIRouter, Depends, HTTPException, Request

from app.api.private_request import PrivateRequestRoute
from app.modules.mosques.schemas import NearbyMosquesRequest, NearbyMosquesResponse
from app.modules.mosques.service import (
    InvalidMosqueProviderResponseError,
    MosqueProviderUnavailableError,
    MosqueService,
)

# PrivateRequestRoute replaces validation errors that would echo coordinates.
router = APIRouter(
    prefix="/mosques", tags=["Nearby mosques"], route_class=PrivateRequestRoute
)


def get_mosque_service(request: Request) -> MosqueService:
    return cast(MosqueService, request.app.state.mosque_service)


# POST keeps coordinates in the body, out of access-log URLs.
@router.post("/nearby", response_model=NearbyMosquesResponse)
async def nearby_mosques(
    body: NearbyMosquesRequest,
    service: Annotated[MosqueService, Depends(get_mosque_service)],
) -> NearbyMosquesResponse:
    try:
        return await service.nearby(body)
    except MosqueProviderUnavailableError:
        raise HTTPException(
            status_code=503, detail="Nearby place search is temporarily unavailable."
        ) from None
    except InvalidMosqueProviderResponseError:
        raise HTTPException(
            status_code=502, detail="Invalid response from place provider."
        ) from None
