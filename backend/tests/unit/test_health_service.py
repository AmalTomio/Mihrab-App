import asyncio
from datetime import timedelta
from unittest.mock import AsyncMock, MagicMock

from pydantic import SecretStr
from sqlalchemy.ext.asyncio import AsyncEngine

from app.core.config import Settings
from app.modules.health.service import HealthService


# Create pretend settings so tests do not need our real .env file.
def create_test_service() -> HealthService:
    settings = Settings(
        _env_file=None,
        app_name="Mihrab Test API",
        app_version="0.1.0",
        app_environment="testing",
        database_url=SecretStr("postgresql+asyncpg://test:test@localhost:5432/test"),
    )

    # Return a health service using our pretend settings.
    return HealthService(settings)


# TEST 1: Check whether our health service returns correct information.
def test_liveness_returns_correct_information() -> None:
    service = create_test_service()

    # Ask the service whether our application is running.
    response = service.check_liveness()

    # Check each piece of information returned by the service.
    assert response.status == "ok"
    assert response.service == "Mihrab Test API"
    assert response.version == "0.1.0"

    # Make sure the timestamp uses UTC time.
    assert response.timestamp.utcoffset() == timedelta(0)


# TEST 2: Pretend PostgreSQL is working correctly.
def test_readiness_database_connected() -> None:
    service = create_test_service()

    # Create a pretend database engine and connection.
    engine = MagicMock(spec=AsyncEngine)
    connection = AsyncMock()

    # Make the pretend engine return our pretend connection.
    engine.connect.return_value.__aenter__.return_value = connection

    # Run the asynchronous database health check.
    response = asyncio.run(service.check_readiness(engine))

    # The service should tell us that PostgreSQL is connected.
    assert response.status == "ok"
    assert response.database == "connected"

    # Make sure the service actually tried to execute a database query.
    connection.execute.assert_awaited_once()


# TEST 3: Pretend the database cannot be reached.
def test_readiness_database_unavailable() -> None:
    service = create_test_service()

    # Create a database engine that fails when we connect to it.
    engine = MagicMock(spec=AsyncEngine)
    engine.connect.side_effect = OSError("Connection refused")

    # Ask the health service to check this unavailable database.
    response = asyncio.run(service.check_readiness(engine))

    # The service should return a controlled failure instead of crashing.
    assert response.status == "unavailable"
    assert response.database == "unavailable"


# TEST 4: Pretend the database takes too long to respond.
def test_readiness_database_timeout() -> None:
    service = create_test_service()

    # Make the pretend database report that it ran out of time.
    engine = MagicMock(spec=AsyncEngine)
    engine.connect.side_effect = TimeoutError("Database timeout")

    # Run the readiness check.
    response = asyncio.run(service.check_readiness(engine))

    # A slow database should be reported as unavailable.
    assert response.status == "unavailable"
    assert response.database == "unavailable"
