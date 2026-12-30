import asyncio
from collections.abc import Callable, Iterator
from contextlib import asynccontextmanager

import httpx
import pytest
import structlog
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.modules.mosques import service as service_module
from app.modules.mosques.router import router
from app.modules.mosques.service import MAX_RAW_ELEMENTS, MAX_RESULTS, MosqueService

# Public example point near Masjid Negara, Kuala Lumpur.
LAT, LON = 3.1420, 101.6918


def node(osm_id: int, dlat: float, name: str | None = None, **tags: str) -> dict:
    data = {"type": "node", "id": osm_id, "lat": LAT + dlat, "lon": LON}
    all_tags = dict(tags)
    if name:
        all_tags["name"] = name
    if all_tags:
        data["tags"] = all_tags
    return data


class Fake:
    """Pretend Overpass: returns a queued answer per request."""

    def __init__(self) -> None:
        self.answers: list[Callable[[httpx.Request], httpx.Response]] = []
        self.requests: list[httpx.Request] = []

    def handle(self, request: httpx.Request) -> httpx.Response:
        self.requests.append(request)
        answer = self.answers.pop(0) if len(self.answers) > 1 else self.answers[0]
        return answer(request)

    def reply(self, elements: list) -> Callable[[httpx.Request], httpx.Response]:
        return lambda _r: httpx.Response(200, json={"elements": elements})


@pytest.fixture
def fake() -> Fake:
    return Fake()


@pytest.fixture
def client(fake: Fake) -> Iterator[TestClient]:
    @asynccontextmanager
    async def lifespan(app: FastAPI):
        async with httpx.AsyncClient(
            transport=httpx.MockTransport(fake.handle)
        ) as http:
            app.state.mosque_service = MosqueService(http)
            yield

    app = FastAPI(lifespan=lifespan)
    app.include_router(router, prefix="/api/v1")
    with TestClient(app) as test_client:
        yield test_client


def post(client: TestClient, **body: object) -> httpx.Response:
    return client.post(
        "/api/v1/mosques/nearby", json={"latitude": LAT, "longitude": LON, **body}
    )


def test_success_sorted_with_metadata(client: TestClient, fake: Fake) -> None:
    fake.answers = [
        fake.reply(
            [
                node(2, 0.005, "Far", **{"addr:street": "Jalan A", "addr:city": "KL"}),
                node(1, 0.001, "Near"),
                {
                    "type": "way",
                    "id": 3,
                    "center": {"lat": LAT + 0.003, "lon": LON},
                    "tags": {"religion": "muslim"},
                },
            ]
        )
    ]
    response = post(client)
    assert response.status_code == 200
    data = response.json()
    assert [p["osm_id"] for p in data["places"]] == [1, 3, 2]
    assert data["places"][0]["name"] == "Near"
    assert data["places"][1]["name"] is None  # unknown name is never invented
    assert data["places"][2]["address"]["street"] == "Jalan A"
    assert data["places"][0]["address"]["street"] is None
    assert data["places"][0]["distance_kind"] == "straight_line"
    assert 100 <= data["places"][0]["distance_m"] <= 120
    assert data["radius_used_m"] == 3000
    assert data["attribution"] == {
        "text": "© OpenStreetMap contributors",
        "url": "https://www.openstreetmap.org/copyright",
    }
    assert data["routing"]["status"] == "unavailable"
    # Coordinates travel in the POST body only, snapped to a coarse grid.
    request = fake.requests[0]
    assert request.method == "POST"
    assert request.url.query == b""
    assert b"3.142" in request.content and b"3.1420" not in request.content


def test_empty_expands_radius(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([]), fake.reply([]), fake.reply([node(1, 0.06, "M")])]
    data = post(client).json()
    assert data["radius_used_m"] == 10000
    assert data["total"] == 1
    assert len(fake.requests) == 3


def test_all_empty_stops_at_25km(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([])]
    data = post(client).json()
    assert data["total"] == 0 and data["radius_used_m"] == 25000
    assert len(fake.requests) == 4


def test_custom_start_radius(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([])]
    assert post(client, radius_m=6000).json()["radius_used_m"] == 25000
    assert len(fake.requests) == 3  # 6000, 10000, 25000


def test_dedupe_and_invalid_elements(client: TestClient, fake: Fake) -> None:
    fake.answers = [
        fake.reply(
            [
                node(1, 0.001, "Masjid X"),
                node(1, 0.001, "Masjid X"),  # same osm id
                {
                    "type": "way",
                    "id": 9,
                    "center": {"lat": LAT + 0.0011, "lon": LON},
                    "tags": {"name": "masjid x"},
                },  # same building as way
                node(4, 0.002, "Masjid Y"),
                {"type": "way", "id": 5},  # no center
                {"type": "node", "id": 6, "lat": 999, "lon": 0},
                "junk",
            ]
        )
    ]
    ids = [p["osm_id"] for p in post(client).json()["places"]]
    assert ids == [1, 4]


def test_result_cap(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([node(i, 0.0001 * i, f"M{i}") for i in range(1, 81)])]
    data = post(client).json()
    assert data["total"] == MAX_RESULTS == len(data["places"])
    assert data["truncated"] is True


def test_cache_reuses_upstream_result(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([node(1, 0.001, "M")])]
    post(client)
    nearby = client.post(
        "/api/v1/mosques/nearby",
        json={"latitude": LAT + 0.0001, "longitude": LON},
    )
    assert nearby.status_code == 200
    assert len(fake.requests) == 1


def test_timeout_is_503(client: TestClient, fake: Fake) -> None:
    def boom(request: httpx.Request) -> httpx.Response:
        raise httpx.ReadTimeout("t", request=request)

    fake.answers = [boom]
    response = post(client)
    assert response.status_code == 503
    assert str(LAT) not in response.text


@pytest.mark.parametrize("status", [429, 504])
def test_rate_limit_and_gateway_timeout_are_503(
    client: TestClient, fake: Fake, status: int
) -> None:
    fake.answers = [lambda _r: httpx.Response(status, text="busy")]
    response = post(client)
    assert response.status_code == 503
    assert (
        response.json()["detail"] == "Nearby place search is temporarily unavailable."
    )


def test_runtime_error_remark_is_503(client: TestClient, fake: Fake) -> None:
    fake.answers = [
        lambda _r: httpx.Response(
            200, json={"elements": [], "remark": "runtime error: timeout"}
        )
    ]
    assert post(client).status_code == 503


@pytest.mark.parametrize(
    "answer",
    [
        lambda _r: httpx.Response(200, text="<html>nope"),
        lambda _r: httpx.Response(200, json=["x"]),
        lambda _r: httpx.Response(200, json={"elements": "x"}),
        lambda _r: httpx.Response(400, text="bad"),
    ],
)
def test_malformed_payload_is_502(client: TestClient, fake: Fake, answer) -> None:
    fake.answers = [answer]
    assert post(client).status_code == 502


@pytest.mark.parametrize(
    "body",
    [
        {"latitude": 123.456, "longitude": 101.6918},
        {"latitude": 3.1420, "longitude": 987.654},
        {"latitude": 3.1420},
        {"latitude": 3.1420, "longitude": 101.6918, "radius_m": 10},
        {"latitude": "3.142xyz", "longitude": 101.6918},
    ],
)
def test_validation_error_has_no_coordinates(client: TestClient, body: dict) -> None:
    response = client.post("/api/v1/mosques/nearby", json=body)
    assert response.status_code == 422
    assert response.json() == {"detail": "Invalid request.", "code": "invalid_request"}
    for value in ("123.456", "987.654", "3.142", "101.69"):
        assert value not in response.text


def test_logs_never_contain_coordinates(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([node(1, 0.001, "M")])]
    with structlog.testing.capture_logs() as logs:
        post(client)
    assert logs
    text = str(logs)
    assert "3.14" not in text and "101.69" not in text


def test_query_radius_has_snap_margin(client: TestClient, fake: Fake) -> None:
    fake.answers = [fake.reply([])]
    post(client, radius_m=3000)
    assert b"around%3A3100%2C" in fake.requests[0].content or (
        b"around:3100," in fake.requests[0].content
    )


def test_precise_radius_filter_still_applies(client: TestClient, fake: Fake) -> None:
    # ~2.95 km north is inside 3000 m; ~3.05 km is inside the 3100 m query but out.
    fake.answers = [fake.reply([node(1, 0.0265, "In"), node(2, 0.0274, "Out")])]
    data = post(client, radius_m=3000).json()
    assert [p["osm_id"] for p in data["places"]] == [1]
    assert data["radius_used_m"] == 3000


def test_raw_cap_sets_truncated(client: TestClient, fake: Fake) -> None:
    elements = [node(i, 0.0001 * i, f"M{i}") for i in range(1, MAX_RAW_ELEMENTS + 1)]
    fake.answers = [fake.reply(elements)]
    data = post(client).json()
    assert data["truncated"] is True
    assert len(fake.requests) == 1  # no bigger radius is tried


def test_overall_timeout_is_503(
    client: TestClient, fake: Fake, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(service_module, "OVERALL_TIMEOUT_SECONDS", 0.05)

    async def slow(request: httpx.Request) -> httpx.Response:
        await asyncio.sleep(1)
        return httpx.Response(200, json={"elements": []})

    fake.answers = [slow]  # type: ignore[list-item]
    assert post(client).status_code == 503
