from typing import Annotated, cast

from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy.exc import SQLAlchemyError

from app.modules.locations.schemas import ZoneCode
from app.modules.timetables.providers import (
    InvalidTimetable,
    TimetableNotPublished,
    TimetableUnavailable,
)
from app.modules.timetables.schemas import AnnualTimetable, Country
from app.modules.timetables.service import TimetableService

router = APIRouter(prefix="/prayer-times", tags=["Prayer timetable"])


def get_timetable_service(request: Request) -> TimetableService:
    return cast(TimetableService, request.app.state.timetable_service)


@router.get("/calendar", response_model=AnnualTimetable)
async def annual_calendar(
    service: Annotated[TimetableService, Depends(get_timetable_service)],
    country_code: Country,
    year: Annotated[int, Query(ge=2000, le=2100)],
    zone_code: Annotated[ZoneCode | None, Query()] = None,
) -> AnnualTimetable:
    if (country_code == "MY") != (zone_code is not None):
        raise HTTPException(
            status_code=422,
            detail="Malaysia requires a zone. Singapore uses a national timetable.",
        )
    try:
        return await service.calendar(country_code, zone_code, year)
    except TimetableNotPublished:
        raise HTTPException(
            status_code=404, detail="No applicable timetable is published."
        ) from None
    except InvalidTimetable:
        raise HTTPException(
            status_code=502,
            detail="The official timetable response could not be validated.",
        ) from None
    except (TimetableUnavailable, SQLAlchemyError):
        raise HTTPException(
            status_code=503, detail="The timetable service is temporarily unavailable."
        ) from None
