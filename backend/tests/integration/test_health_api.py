from collections.abc import Iterator
from datetime import datetime, timedelta
from unittest.mock import AsyncMock, MagicMock

import pytest
from fastapi.testclient import TestClient
from sqlalchemy.ext.asyncio import AsyncEngine

from app.core.config import get_settings
from app.main import app


# Prepare a fresh pretend database for each API test.
@pytest.fixture
def database_engine() -> MagicMock:
    engine = MagicMock(spec=AsyncEngine)
    connection = AsyncMock()

    # Make database connections succeed by default.
    engine.connect.return_value.__aenter__.return_value = connection

    return engine


# Prepare a test version of our FastAPI application.
@pytest.fixture
def client(
    monkeypatch: pytest.MonkeyPatch,
    database_engine: MagicMock,
) -> Iterator[TestClient]:
    # Replace the real database engine with our pretend database.
    # This keeps automated API tests independent from Docker.
    monkeypatch.setattr(
        "app.main.create_database_engine",
        lambda settings: database_engine,
    )

    # Start our test application.
    with TestClient(app) as test_client:
        # Give the running test application to our test functions.
        yield test_client

    # TestClient automatically shuts down the application afterward.


# TEST 1: Make sure our liveness API returns HTTP 200.
def test_health_endpoint(client: TestClient) -> None:
    # Send a pretend HTTP request to FastAPI.
    response = client.get("/api/v1/health")

    # Turn the server's JSON answer into a Python dictionary.
    data = response.json()

    # Check that the request succeeded.
    assert response.status_code == 200
    assert data["status"] == "ok"
    assert data["service"] == get_settings().app_name
    assert data["version"] == get_settings().app_version

    # Check that the server returned a valid UTC timestamp.
    timestamp = datetime.fromisoformat(data["timestamp"])
    assert timestamp.utcoffset() == timedelta(0)


# TEST 2: Make sure readiness succeeds when PostgreSQL responds.
def test_readiness_endpoint_connected(client: TestClient) -> None:
    response = client.get("/api/v1/health/ready")
    data = response.json()

    assert response.status_code == 200
    assert data["status"] == "ok"
    assert data["database"] == "connected"


# TEST 3: Make sure readiness returns HTTP 503 when PostgreSQL fails.
def test_readiness_endpoint_unavailable(
    client: TestClient,
    database_engine: MagicMock,
) -> None:
    # Make our pretend database stop accepting connections.
    database_engine.connect.side_effect = OSError("Connection refused")

    response = client.get("/api/v1/health/ready")
    data = response.json()

    # HTTP 503 means the service is temporarily unavailable.
    assert response.status_code == 503
    assert data["status"] == "unavailable"
    assert data["database"] == "unavailable"


# TEST 4: Make sure FastAPI remains alive when PostgreSQL fails.
def test_liveness_remains_available(
    client: TestClient,
    database_engine: MagicMock,
) -> None:
    # Pretend the database has stopped working.
    database_engine.connect.side_effect = OSError("Connection refused")

    # Ask whether the FastAPI application itself is alive.
    response = client.get("/api/v1/health")

    # FastAPI should still be running even if PostgreSQL is down.
    assert response.status_code == 200
    assert response.json()["status"] == "ok"

    # The liveness endpoint should not attempt to use the database.
    database_engine.connect.assert_not_called()


# TEST 5: Make sure an unknown API address returns HTTP 404.
def test_unknown_endpoint(client: TestClient) -> None:
    response = client.get("/api/v1/unknown")

    assert response.status_code == 404


# TEST 6: Make sure the health endpoint rejects the wrong HTTP method.
def test_health_rejects_post_request(client: TestClient) -> None:
    # Our health endpoint only supports GET requests.
    response = client.post("/api/v1/health")

    # HTTP 405 means this request method is not allowed.
    assert response.status_code == 405
