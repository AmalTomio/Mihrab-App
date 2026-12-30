from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

ATTRIBUTION_TEXT = "© OpenStreetMap contributors"
ATTRIBUTION_URL = "https://www.openstreetmap.org/copyright"


# The request body. Precise coordinates live here and never in the URL.
class NearbyMosquesRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    latitude: float = Field(ge=-90, le=90, allow_inf_nan=False)
    longitude: float = Field(ge=-180, le=180, allow_inf_nan=False)
    # Optional first search radius. Larger steps are still tried if it is empty.
    radius_m: int | None = Field(default=None, ge=500, le=25_000)


# Address parts are returned only when the mapper tagged them.
class PlaceAddress(BaseModel):
    house_number: str | None = None
    street: str | None = None
    city: str | None = None
    postcode: str | None = None


class MosquePlace(BaseModel):
    # Unknown names stay null. The client labels them; we never invent one.
    name: str | None = None
    address: PlaceAddress
    osm_type: Literal["node", "way", "relation"]
    osm_id: int
    latitude: float
    longitude: float
    distance_m: int
    distance_kind: Literal["straight_line"] = "straight_line"


class Attribution(BaseModel):
    text: str = ATTRIBUTION_TEXT
    url: str = ATTRIBUTION_URL


# No routing provider has been selected, so route data is explicitly unavailable.
class Routing(BaseModel):
    status: Literal["unavailable"] = "unavailable"
    reason: str = "no_routing_provider_selected"


class NearbyMosquesResponse(BaseModel):
    total: int
    radius_used_m: int
    # True when the result list was cut at the maximum result count.
    truncated: bool
    provider: Literal["openstreetmap_overpass"] = "openstreetmap_overpass"
    attribution: Attribution = Attribution()
    routing: Routing = Routing()
    places: list[MosquePlace]
