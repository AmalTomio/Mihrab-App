from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, StringConstraints

# A country code must contain exactly two uppercase letters.
# For example, MY means Malaysia and GB means the United Kingdom.
CountryCode = Annotated[
    str,
    StringConstraints(pattern=r"^[A-Z]{2}$"),
]

# Check that a prayer zone code has the expected shape.
# Examples include SGR01, WLY01 and JHR02.
ZoneCode = Annotated[
    str,
    StringConstraints(pattern=r"^[A-Z]{3}[0-9]{2}$"),
]

# Reject empty text and remove unnecessary spaces.
NonEmptyString = Annotated[
    str,
    StringConstraints(strip_whitespace=True, min_length=1),
]


# Describe one prayer zone using Mihrab's own field names.
class PrayerZoneResponse(BaseModel):
    model_config = ConfigDict(frozen=True)

    country_code: CountryCode
    zone_code: ZoneCode
    region: NonEmptyString
    area_description: NonEmptyString
    timezone: str


# Describe the complete list of zones sent to the mobile app.
class PrayerZoneListResponse(BaseModel):
    country_code: CountryCode

    # Tell the app whether this provider supports the country.
    coverage: Literal["available", "unsupported"]

    total: int
    provider: str | None = None

    # Record when the information was downloaded.
    # This is not the year when the zones became effective.
    fetched_at: datetime | None = None

    zones: tuple[PrayerZoneResponse, ...]


# Describe the GPS information received from our mobile app.
class LocationResolveRequest(BaseModel):
    country_code: CountryCode

    # Latitude measures how far north or south we are.
    latitude: float = Field(
        ge=-90,
        le=90,
        allow_inf_nan=False,
    )

    # Longitude measures how far east or west we are.
    longitude: float = Field(
        ge=-180,
        le=180,
        allow_inf_nan=False,
    )
    accuracy_meters: float | None = Field(default=None, ge=0, allow_inf_nan=False)
    is_precise: bool | None = None
    border_ambiguous: bool = False
    region: str | None = Field(default=None, max_length=120)


# Describe the answer returned after looking up a location.
class LocationResolveResponse(BaseModel):
    country_code: CountryCode

    # A location can have a detected zone or use a country
    # where Malaysian prayer zones are not applicable.
    status: Literal["resolved", "unsupported", "unresolved"]

    region: str | None = None
    region_code: str | None = None
    district: str | None = None
    zone_code: ZoneCode | None = None
    timezone: str | None = None
    provider: str | None = None


# These classes describe the original third-party API answers.
# Keep them separate so external changes do not affect Flutter.
class WaktuSolatZonePayload(BaseModel):
    jakimCode: ZoneCode
    negeri: NonEmptyString
    daerah: NonEmptyString


class WaktuSolatLocationPayload(BaseModel):
    zone: ZoneCode
    state: NonEmptyString
    district: NonEmptyString
