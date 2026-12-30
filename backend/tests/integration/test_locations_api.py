from collections.abc import Iterator

import httpx
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.modules.locations.providers.waktu_solat import (
    WaktuSolatProvider,
)
from app.modules.locations.router import (
    get_location_service,
    router,
)
from app.modules.locations.service import LocationService

# These are pretend provider answers used only in our tests.
# Production information always comes from the external API.
SAMPLE_ZONES = [
    {
        "jakimCode": "SGR01",
        "negeri": "Selangor",
        "daerah": "Gombak, Petaling, Sepang",
    },
    {
        "jakimCode": "WLY01",
        "negeri": "Wilayah Persekutuan",
        "daerah": "Kuala Lumpur, Putrajaya",
    },
]


# Create a pretend external API so our tests never need
# to use the real Waktu Solat service.
class FakeProviderAPI:
    def __init__(self) -> None:
        self.catalog_requests = 0
        self.location_requests = 0
        self.fail = False
        self.timeout = False
        self.invalid_payload = False
        self.zone = "WLY01"

    # Decide how the pretend service should answer each request.
    def handle(
        self,
        request: httpx.Request,
    ) -> httpx.Response:
        if self.timeout:
            raise httpx.ReadTimeout(
                "Test timeout",
                request=request,
            )

        if self.fail:
            return httpx.Response(503)

        path = request.url.path

        # Return our pretend prayer zone catalogue.
        if path == "/zones":
            self.catalog_requests += 1

            if self.invalid_payload:
                return httpx.Response(
                    200,
                    json={"unexpected": True},
                )

            return httpx.Response(
                200,
                json=SAMPLE_ZONES,
            )

        # Return our pretend GPS lookup result.
        if path == "/zones/3.139/101.6869":
            self.location_requests += 1

            return httpx.Response(
                200,
                json={
                    "zone": self.zone,
                    "state": "KUL",
                    "district": "W.P. Kuala Lumpur",
                },
            )

        return httpx.Response(404)


# Prepare a fresh external API simulator for each test.
@pytest.fixture
def fake_api() -> FakeProviderAPI:
    return FakeProviderAPI()


# Prepare a FastAPI application that uses our pretend provider.
@pytest.fixture
def client(
    fake_api: FakeProviderAPI,
) -> Iterator[TestClient]:
    app = FastAPI()
    app.include_router(router, prefix="/api/v1")

    # Redirect all external requests to our pretend API.
    provider = WaktuSolatProvider(
        transport=httpx.MockTransport(fake_api.handle),
    )

    service = LocationService(
        malaysia_provider=provider,
    )

    # Use our test service instead of the real application service.
    app.dependency_overrides[get_location_service] = lambda: service

    with TestClient(app) as test_client:
        yield test_client

    # Remove the temporary settings after testing.
    app.dependency_overrides.clear()


# TEST 1: Check that the API converts external zone data
# into Mihrab's own format.
def test_prayer_zone_catalogue(
    client: TestClient,
) -> None:
    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "MY"},
    )

    data = response.json()

    assert response.status_code == 200
    assert data["total"] == 2
    assert data["coverage"] == "available"
    assert data["provider"] == "waktu_solat"
    assert data["fetched_at"] is not None

    first_zone = data["zones"][0]

    assert first_zone["zone_code"] == "SGR01"
    assert first_zone["region"] == "Selangor"


# TEST 2: Make sure country codes can be normalized.
def test_lowercase_country_code(
    client: TestClient,
) -> None:
    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "my"},
    )

    assert response.status_code == 200
    assert response.json()["country_code"] == "MY"


# TEST 3: Make sure repeated requests reuse the cached catalogue.
def test_catalogue_cache(
    client: TestClient,
    fake_api: FakeProviderAPI,
) -> None:
    for _ in range(3):
        response = client.get(
            "/api/v1/prayer-zones",
            params={"country_code": "MY"},
        )

        assert response.status_code == 200

    # Three Mihrab requests should only require one external request.
    assert fake_api.catalog_requests == 1


# TEST 4: Make sure unsupported countries do not contact
# the Malaysian provider.
def test_unsupported_country(
    client: TestClient,
    fake_api: FakeProviderAPI,
) -> None:
    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "GB"},
    )

    assert response.status_code == 200
    assert response.json()["coverage"] == "unsupported"
    assert response.json()["zones"] == []
    assert fake_api.catalog_requests == 0


# TEST 5: Reject incorrect country codes.
def test_invalid_country_code(
    client: TestClient,
) -> None:
    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "Malaysia"},
    )

    assert response.status_code == 422
    assert response.json() == {"detail": "Invalid request.", "code": "invalid_request"}


# TEST 6: Check GPS-based Malaysian prayer zone detection.
def test_resolve_malaysian_location(
    client: TestClient,
) -> None:
    response = client.post(
        "/api/v1/locations/resolve",
        json={
            "country_code": "MY",
            "latitude": 3.1390,
            "longitude": 101.6869,
        },
    )

    data = response.json()

    assert response.status_code == 200
    assert data["status"] == "resolved"
    assert data["zone_code"] == "WLY01"
    assert data["region"] == "Wilayah Persekutuan"
    assert data["region_code"] == "KUL"
    assert data["district"] == "W.P. Kuala Lumpur"


# TEST 7: Never use Malaysian zones for international locations.
def test_resolve_international_location(
    client: TestClient,
    fake_api: FakeProviderAPI,
) -> None:
    response = client.post(
        "/api/v1/locations/resolve",
        json={
            "country_code": "GB",
            "latitude": 51.5074,
            "longitude": -0.1278,
        },
    )

    assert response.status_code == 200
    assert response.json()["status"] == "unsupported"
    assert response.json()["zone_code"] is None
    assert fake_api.location_requests == 0


# TEST 8: Reject GPS coordinates outside their allowed ranges.
@pytest.mark.parametrize(
    ("latitude", "longitude"),
    [
        (91, 100),
        (-91, 100),
        (3, 181),
        (3, -181),
    ],
)
def test_invalid_coordinates(
    client: TestClient,
    latitude: float,
    longitude: float,
) -> None:
    response = client.post(
        "/api/v1/locations/resolve",
        json={
            "country_code": "MY",
            "latitude": latitude,
            "longitude": longitude,
        },
    )

    assert response.status_code == 422


# TEST 9: Return a safe error when the provider stops working.
def test_provider_unavailable(
    client: TestClient,
    fake_api: FakeProviderAPI,
) -> None:
    fake_api.fail = True

    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "MY"},
    )

    assert response.status_code == 503


# TEST 10: Handle invalid information from the provider.
def test_invalid_provider_response(
    client: TestClient,
    fake_api: FakeProviderAPI,
) -> None:
    fake_api.invalid_payload = True

    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "MY"},
    )

    assert response.status_code == 502


# TEST 11: Handle slow external services gracefully.
def test_provider_timeout(
    client: TestClient,
    fake_api: FakeProviderAPI,
) -> None:
    fake_api.timeout = True

    response = client.get(
        "/api/v1/prayer-zones",
        params={"country_code": "MY"},
    )

    assert response.status_code == 503


@pytest.mark.parametrize("coordinates", [[1.29, 103.85], [1.44, 103.78]])
def test_singapore_national_timetable(client, fake_api, coordinates):
    zones = client.get("/api/v1/prayer-zones", params={"country_code": "SG"}).json()
    assert zones["coverage"] == "available"
    assert zones["zones"] == []
    latitude, longitude = coordinates
    result = client.post(
        "/api/v1/locations/resolve",
        json={
            "country_code": "SG",
            "latitude": latitude,
            "longitude": longitude,
            "is_precise": True,
            "accuracy_meters": 23,
        },
    ).json()
    assert (result["status"], result["zone_code"], result["timezone"]) == (
        "resolved",
        None,
        "Asia/Singapore",
    )
    assert fake_api.location_requests + fake_api.catalog_requests == 0


@pytest.mark.parametrize(
    "extra",
    [
        {"is_precise": False},
        {"accuracy_meters": 501},
        {"border_ambiguous": True},
    ],
)
def test_inaccurate_fix_does_not_share_coordinates(client, fake_api, extra):
    result = client.post(
        "/api/v1/locations/resolve",
        json={
            "country_code": "MY",
            "latitude": 3.139,
            "longitude": 101.6869,
            **extra,
        },
    ).json()
    assert result["status"] == "unresolved"
    assert result["zone_code"] is None
    assert fake_api.location_requests == 0


@pytest.mark.parametrize(
    ("region", "status"),
    [
        ("Selangor", "unresolved"),
        ("Federal Territory of Kuala Lumpur", "resolved"),
        ("Kuala Lumpur", "resolved"),
    ],
)
def test_lookup_checks_geocoded_region(client, region, status):
    response = client.post(
        "/api/v1/locations/resolve",
        json={
            "country_code": "MY",
            "latitude": 3.139,
            "longitude": 101.6869,
            "region": region,
        },
    )
    assert response.json()["status"] == status


def test_missing_zone_stays_unresolved_with_recent_catalogue(client, fake_api):
    fake_api.zone = "SGR99"
    for _ in range(2):
        result = client.post(
            "/api/v1/locations/resolve",
            json={
                "country_code": "MY",
                "latitude": 3.139,
                "longitude": 101.6869,
            },
        ).json()
        assert result["status"] == "unresolved"
    assert fake_api.catalog_requests == 1


def test_invalid_location_body_never_echoes_coordinates(client):
    for body in ("{invalid private text", '{"latitude":91.234567}', '["private text"]'):
        response = client.post(
            "/api/v1/locations/resolve",
            content=body,
            headers={"content-type": "application/json"},
        )
        assert response.status_code == 422
        assert response.json() == {
            "detail": "Invalid request.",
            "code": "invalid_request",
        }
