from calendar import isleap
from datetime import date, datetime, time
from itertools import pairwise
from typing import Annotated, Literal, Self

from pydantic import BaseModel, ConfigDict, Field, StringConstraints, model_validator

ClockTime = Annotated[
    str, StringConstraints(pattern=r"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$")
]
HijriDate = Annotated[
    str,
    StringConstraints(pattern=r"^[0-9]{4}-(?:0[1-9]|1[0-2])-(?:0[1-9]|[12][0-9]|30)$"),
]
Country = Literal["MY", "SG"]
ProviderName = Literal["waktu_solat", "muis_data_gov_sg"]
Authority = Literal["JAKIM", "MUIS"]
TIMEZONES = {"MY": "Asia/Kuala_Lumpur", "SG": "Asia/Singapore"}


class TimetableDay(BaseModel):
    model_config = ConfigDict(frozen=True)
    date: date
    fajr: ClockTime
    sunrise: ClockTime | None = None
    dhuhr: ClockTime
    asr: ClockTime
    maghrib: ClockTime
    isha: ClockTime
    imsak: ClockTime | None = None
    dhuha: ClockTime | None = None
    hijri_date: HijriDate | None = None

    @model_validator(mode="after")
    def validate_order(self) -> Self:
        ordered = (
            self.imsak,
            self.fajr,
            self.sunrise,
            self.dhuha,
            self.dhuhr,
            self.asr,
            self.maghrib,
            self.isha,
        )
        times = [time.fromisoformat(value) for value in ordered if value is not None]
        if any(current >= following for current, following in pairwise(times)):
            raise ValueError("Prayer times are out of order or duplicated.")
        return self


class AnnualTimetable(BaseModel):
    model_config = ConfigDict(frozen=True)
    country_code: Country
    zone_code: str | None
    timezone: str
    year: int
    provider: ProviderName
    authority: Authority
    source_url: str
    fetched_at: datetime
    complete: bool
    stale: bool = False
    days: tuple[TimetableDay, ...] = Field(min_length=1, max_length=366)

    @model_validator(mode="after")
    def validate_annual_coverage(self) -> Self:
        dates = [day.date for day in self.days]
        if any(item.year != self.year for item in dates) or dates != sorted(set(dates)):
            raise ValueError(
                "Dates must be unique, ordered and inside the requested year."
            )
        if self.complete != (len(dates) == 365 + isleap(self.year)):
            raise ValueError("Coverage does not match the number of dates.")
        if self.fetched_at.utcoffset() is None:
            raise ValueError("The source timestamp must include its timezone.")
        if self.timezone != TIMEZONES[self.country_code]:
            raise ValueError("The timetable timezone does not match its country.")
        if self.country_code == "MY":
            if (
                self.zone_code is None
                or self.provider != "waktu_solat"
                or self.authority != "JAKIM"
            ):
                raise ValueError("Malaysia requires a JAKIM zone.")
        elif (
            self.zone_code is not None
            or self.provider != "muis_data_gov_sg"
            or self.authority != "MUIS"
        ):
            raise ValueError("Singapore uses a national MUIS timetable.")
        return self
