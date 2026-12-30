from calendar import monthrange
from collections.abc import Callable, Iterator
from contextlib import asynccontextmanager

import httpx
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.modules.hijri.router import router
from app.modules.hijri.service import HijriService


def payload(year: int = 2026, month: int = 12, **override: object) -> dict:
    data = []
    for day in range(1, monthrange(year, month)[1] + 1):
        data.append(
            {
                "gregorian": {"date": f"{day:02d}-{month:02d}-{year}"},
                # Real AlAdhan sends day/year as strings and month number as int.
                "hijri": {
                    "day": str(day % 30 + 1),
                    "month": {"number": 7},
                    "year": "1448",
                },
            }
        )
    return {"code": 200, "data": data, **override}


class Upstream:
    def __init__(self) -> None:
        self.calls = 0
        self.answer: Callable[[], httpx.Response] = lambda: httpx.Response(
            200, json=payload()
        )

    def handle(self, request: httpx.Request) -> httpx.Response:
        self.calls += 1
        assert request.url.params["calendarMethod"] == "UAQ"
        return self.answer()


@pytest.fixture
def upstream() -> Upstream:
    return Upstream()


@pytest.fixture
def client(upstream: Upstream) -> Iterator[TestClient]:
    @asynccontextmanager
    async def lifespan(app: FastAPI):
        async with httpx.AsyncClient(
            transport=httpx.MockTransport(upstream.handle)
        ) as http:
            app.state.hijri_service = HijriService(http)
            yield

    app = FastAPI(lifespan=lifespan)
    app.include_router(router, prefix="/api/v1")
    with TestClient(app) as test_client:
        yield test_client


URL = "/api/v1/hijri/calendar"


def test_happy_path_normalizes_strings(client: TestClient) -> None:
    body = client.get(URL, params={"year": 2026, "month": 12}).json()
    assert (body["source"], body["method"], body["official"]) == (
        "aladhan",
        "UAQ",
        False,
    )
    assert len(body["days"]) == 31
    assert body["days"][0] == {
        "date": "2026-12-01",
        "hijri_day": 2,
        "hijri_month": 7,
        "hijri_year": 1448,
    }


def test_cache_hit_avoids_second_call(client: TestClient, upstream: Upstream) -> None:
    for _ in range(2):
        assert client.get(URL, params={"year": 2026, "month": 12}).status_code == 200
    assert upstream.calls == 1


def bad_day(p: dict) -> dict:
    p["data"][3]["hijri"]["day"] = "abc"
    return p


def missing_day(p: dict) -> dict:
    del p["data"][5]
    return p


def wrong_month(p: dict) -> dict:
    p["data"][0]["gregorian"]["date"] = "01-11-2026"
    return p


def bad_month_number(p: dict) -> dict:
    p["data"][0]["hijri"]["month"]["number"] = 13
    return p


@pytest.mark.parametrize(
    "break_it", [bad_day, missing_day, wrong_month, bad_month_number]
)
def test_malformed_payload_is_502(
    client: TestClient, upstream: Upstream, break_it: Callable[[dict], dict]
) -> None:
    upstream.answer = lambda: httpx.Response(200, json=break_it(payload()))
    response = client.get(URL, params={"year": 2026, "month": 12})
    assert response.status_code == 502


@pytest.mark.parametrize(
    "body", [[], {"code": 500, "data": []}, {"code": 200, "data": "x"}]
)
def test_wrong_shape_is_502(
    client: TestClient, upstream: Upstream, body: object
) -> None:
    upstream.answer = lambda: httpx.Response(200, json=body)
    assert client.get(URL, params={"year": 2026, "month": 12}).status_code == 502


def test_not_json_is_502(client: TestClient, upstream: Upstream) -> None:
    upstream.answer = lambda: httpx.Response(200, content=b"<html>")
    assert client.get(URL, params={"year": 2026, "month": 12}).status_code == 502


def test_provider_5xx_retries_once_then_503(
    client: TestClient, upstream: Upstream
) -> None:
    upstream.answer = lambda: httpx.Response(500)
    assert client.get(URL, params={"year": 2026, "month": 12}).status_code == 503
    assert upstream.calls == 2


def test_timeout_then_success_retries(client: TestClient, upstream: Upstream) -> None:
    answers = [
        lambda: (_ for _ in ()).throw(httpx.ReadTimeout("slow")),
        lambda: httpx.Response(200, json=payload()),
    ]
    upstream.answer = lambda: answers.pop(0)()
    assert client.get(URL, params={"year": 2026, "month": 12}).status_code == 200
    assert upstream.calls == 2


def test_client_4xx_is_503_without_retry_storm(
    client: TestClient, upstream: Upstream
) -> None:
    upstream.answer = lambda: httpx.Response(404)
    assert client.get(URL, params={"year": 2026, "month": 12}).status_code == 503
    assert upstream.calls == 1


@pytest.mark.parametrize(
    "params",
    [
        {"year": 1999, "month": 1},
        {"year": 2101, "month": 1},
        {"year": 2026, "month": 0},
        {"year": 2026, "month": 13},
        {"year": 2026},
    ],
)
def test_validation_422(client: TestClient, upstream: Upstream, params: dict) -> None:
    assert client.get(URL, params=params).status_code == 422
    assert upstream.calls == 0
