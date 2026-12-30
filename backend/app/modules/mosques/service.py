import asyncio
import math
from collections import OrderedDict
from collections.abc import Callable
from time import monotonic
from typing import Any

import httpx
import structlog

from app.modules.mosques.schemas import (
    MosquePlace,
    NearbyMosquesRequest,
    NearbyMosquesResponse,
    PlaceAddress,
)

OVERPASS_URL = "https://overpass-api.de/api/interpreter"
RADIUS_STEPS_M = (3_000, 5_000, 10_000, 25_000)
MAX_RESULTS = 50
# Upper bound for raw elements requested from Overpass (work is capped too).
MAX_RAW_ELEMENTS = 300
CACHE_TTL_SECONDS = 10 * 60
MAX_CACHE_ENTRIES = 256
# About 110 m. Coordinates are snapped to this grid before leaving our server.
GRID_DECIMALS = 3
DEDUPE_DISTANCE_M = 50
OVERALL_TIMEOUT_SECONDS = 40
EARTH_RADIUS_M = 6_371_000
# Snapping moves the query centre by up to ~78 m, so ask Overpass for a slightly
# larger circle; the precise haversine filter then trims to the real radius.
SNAP_MARGIN_M = 100

logger = structlog.get_logger(__name__)


class MosqueProviderUnavailableError(Exception):
    """Overpass is busy, rate limiting us, or unreachable."""


class InvalidMosqueProviderResponseError(Exception):
    """Overpass answered with something we cannot trust."""


# Great-circle distance between two points, in metres.
def haversine_m(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp = p2 - p1
    dl = math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * EARTH_RADIUS_M * math.asin(math.sqrt(a))


def build_query(lat: float, lon: float, radius_m: int) -> str:
    return (
        f"[out:json][timeout:15];"
        f'nwr["amenity"="place_of_worship"]["religion"="muslim"]'
        f"(around:{radius_m + SNAP_MARGIN_M},{lat:.3f},{lon:.3f});"
        f"out center tags {MAX_RAW_ELEMENTS};"
    )


def _clean(value: object) -> str | None:
    if isinstance(value, str) and value.strip():
        return value.strip()[:200]
    return None


# Turn one Overpass element into a place, or None if it is unusable.
def _parse_element(
    element: object,
) -> tuple[str, int, float, float, dict[str, Any]] | None:
    if not isinstance(element, dict):
        return None
    osm_type, osm_id = element.get("type"), element.get("id")
    if osm_type not in ("node", "way", "relation") or not isinstance(osm_id, int):
        return None
    source = element if osm_type == "node" else element.get("center")
    if not isinstance(source, dict):
        return None
    lat, lon = source.get("lat"), source.get("lon")
    if (
        isinstance(lat, bool)
        or isinstance(lon, bool)
        or not isinstance(lat, int | float)
        or not isinstance(lon, int | float)
        or not (-90 <= lat <= 90 and -180 <= lon <= 180)
    ):
        return None
    tags = element.get("tags")
    return (
        osm_type,
        osm_id,
        float(lat),
        float(lon),
        tags if isinstance(tags, dict) else {},
    )


Raw = tuple[str, int, float, float, dict[str, Any]]
# (parsed elements, True when Overpass returned the MAX_RAW_ELEMENTS cap)
RawResult = tuple[list[Raw], bool]


class MosqueService:
    def __init__(
        self,
        client: httpx.AsyncClient,
        clock: Callable[[], float] = monotonic,
    ) -> None:
        self._client = client
        self._clock = clock
        # Process-local cache of raw Overpass results by (grid cell, radius).
        self._cache: OrderedDict[tuple[float, float, int], tuple[float, RawResult]] = (
            OrderedDict()
        )
        # Be polite to the shared Overpass servers: few concurrent queries.
        self._gate = asyncio.Semaphore(2)

    async def nearby(self, request: NearbyMosquesRequest) -> NearbyMosquesResponse:
        start = request.radius_m or RADIUS_STEPS_M[0]
        steps = [start, *(r for r in RADIUS_STEPS_M if r > start)]
        # Snap to a ~100 m grid: better caching and less precise data sent upstream.
        grid_lat = round(request.latitude, GRID_DECIMALS)
        grid_lon = round(request.longitude, GRID_DECIMALS)
        try:
            async with asyncio.timeout(OVERALL_TIMEOUT_SECONDS):
                for radius in steps:
                    raw, capped = await self._raw(grid_lat, grid_lon, radius)
                    places = self._build(raw, request, radius)
                    if places or radius == steps[-1]:
                        break
        except TimeoutError:
            raise MosqueProviderUnavailableError() from None
        # Overpass returns the first N elements, not the nearest. If it hit the cap
        # we flag truncated instead of querying a bigger radius (which would only
        # make the cap worse); the client can ask again with a smaller radius.
        truncated = len(places) > MAX_RESULTS or capped
        places = places[:MAX_RESULTS]
        # Never log coordinates; only coarse counts.
        logger.info("nearby_mosques_searched", radius_m=radius, results=len(places))
        return NearbyMosquesResponse(
            total=len(places),
            radius_used_m=radius,
            truncated=truncated,
            places=places,
        )

    def _build(
        self, raw: list[Raw], request: NearbyMosquesRequest, radius: int
    ) -> list[MosquePlace]:
        seen: set[tuple[str, int]] = set()
        candidates: list[MosquePlace] = []
        for osm_type, osm_id, lat, lon, tags in raw:
            if (osm_type, osm_id) in seen:
                continue
            seen.add((osm_type, osm_id))
            distance = haversine_m(request.latitude, request.longitude, lat, lon)
            if distance > radius:
                continue
            candidates.append(
                MosquePlace(
                    name=_clean(tags.get("name")),
                    address=PlaceAddress(
                        house_number=_clean(tags.get("addr:housenumber")),
                        street=_clean(tags.get("addr:street")),
                        city=_clean(tags.get("addr:city")),
                        postcode=_clean(tags.get("addr:postcode")),
                    ),
                    osm_type=osm_type,  # type: ignore[arg-type]
                    osm_id=osm_id,
                    latitude=lat,
                    longitude=lon,
                    distance_m=round(distance),
                )
            )
        candidates.sort(key=lambda p: (p.distance_m, p.osm_type, p.osm_id))
        # The same building is often mapped as both a node and a way.
        kept: list[MosquePlace] = []
        for place in candidates:
            if place.name is not None and any(
                k.name is not None
                and k.name.casefold() == place.name.casefold()
                and haversine_m(
                    k.latitude, k.longitude, place.latitude, place.longitude
                )
                <= DEDUPE_DISTANCE_M
                for k in kept
            ):
                continue
            kept.append(place)
        return kept

    async def _raw(self, lat: float, lon: float, radius: int) -> RawResult:
        key = (lat, lon, radius)
        now = self._clock()
        hit = self._cache.get(key)
        if hit is not None and now - hit[0] < CACHE_TTL_SECONDS:
            self._cache.move_to_end(key)
            return hit[1]
        raw = await self._query(lat, lon, radius)
        self._cache[key] = (self._clock(), raw)
        self._cache.move_to_end(key)
        while len(self._cache) > MAX_CACHE_ENTRIES:
            self._cache.popitem(last=False)
        return raw

    async def _query(self, lat: float, lon: float, radius: int) -> RawResult:
        try:
            async with self._gate:
                # The query travels in the POST body, never in the URL.
                response = await self._client.post(
                    OVERPASS_URL, data={"data": build_query(lat, lon, radius)}
                )
        except httpx.HTTPError:
            raise MosqueProviderUnavailableError() from None
        if response.status_code in (429, 500, 502, 503, 504):
            raise MosqueProviderUnavailableError()
        if response.status_code != 200:
            raise InvalidMosqueProviderResponseError()
        try:
            payload = response.json()
        except ValueError:
            raise InvalidMosqueProviderResponseError() from None
        if not isinstance(payload, dict) or not isinstance(
            payload.get("elements"), list
        ):
            raise InvalidMosqueProviderResponseError()
        remark = payload.get("remark")
        if isinstance(remark, str) and "runtime error" in remark.lower():
            # Overpass reports timeouts/overload inside a 200 response.
            raise MosqueProviderUnavailableError()
        parsed = (_parse_element(e) for e in payload["elements"])
        capped = len(payload["elements"]) >= MAX_RAW_ELEMENTS
        return [p for p in parsed if p is not None], capped
