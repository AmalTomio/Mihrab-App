from pydantic import BaseModel


class HijriDay(BaseModel):
    date: str  # Gregorian date, YYYY-MM-DD
    hijri_day: int
    hijri_month: int
    hijri_year: int


class HijriCalendar(BaseModel):
    """A CALCULATED Hijri month. It is never an official JAKIM/MUIS date."""

    source: str = "aladhan"
    method: str = "UAQ"
    official: bool = False
    year: int
    month: int
    days: list[HijriDay]
