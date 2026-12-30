from typing import Annotated, cast

from fastapi import APIRouter, Depends, HTTPException, Query, Request

from app.modules.hijri.schemas import HijriCalendar
from app.modules.hijri.service import HijriService, HijriUnavailable, InvalidHijri

router = APIRouter(prefix="/hijri", tags=["Hijri calendar"])


def get_hijri_service(request: Request) -> HijriService:
    return cast(HijriService, request.app.state.hijri_service)


@router.get("/calendar", response_model=HijriCalendar)
async def hijri_calendar(
    service: Annotated[HijriService, Depends(get_hijri_service)],
    year: Annotated[int, Query(ge=2000, le=2100)],
    month: Annotated[int, Query(ge=1, le=12)],
) -> HijriCalendar:
    """Calculated (non-official) fallback; prefer JAKIM/MUIS dates when present."""
    try:
        return await service.calendar(year, month)
    except InvalidHijri:
        raise HTTPException(
            status_code=502,
            detail="The Hijri calendar response could not be validated.",
        ) from None
    except HijriUnavailable:
        raise HTTPException(
            status_code=503, detail="The Hijri calendar is temporarily unavailable."
        ) from None
