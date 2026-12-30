# Import tools that describe function inputs.
from typing import Annotated

# Import FastAPI tools for routes, dependencies and HTTP responses.
from fastapi import APIRouter, Depends, Response, status

# Import the type of our database connection manager.
from sqlalchemy.ext.asyncio import AsyncEngine

# Import our application's settings.
from app.core.config import Settings, get_settings

# Import the function that gives us the shared database engine.
from app.database.dependencies import get_database_engine

# Import the response blueprints and health service.
from app.modules.health.schemas import (
    HealthResponse,
    ReadinessResponse,
)
from app.modules.health.service import HealthService

# Group all health-related endpoints together.
router = APIRouter(
    prefix="/health",
    tags=["Health"],
)


# Check whether the FastAPI application is running.
@router.get(
    "",
    response_model=HealthResponse,
    summary="Application liveness check",
)
async def check_health(
    settings: Annotated[Settings, Depends(get_settings)],
) -> HealthResponse:

    # Ask the health service to check the application.
    service = HealthService(settings)

    return service.check_liveness()


# Check whether our application can communicate with PostgreSQL.
@router.get(
    "/ready",
    response_model=ReadinessResponse,
    summary="Database readiness check",
    responses={
        503: {
            "model": ReadinessResponse,
            "description": "Database unavailable",
        }
    },
)
async def check_readiness(
    response: Response,
    settings: Annotated[Settings, Depends(get_settings)],
    engine: Annotated[AsyncEngine, Depends(get_database_engine)],
) -> ReadinessResponse:

    # Create the service that performs our health checks.
    service = HealthService(settings)

    # Wait for the database readiness check to finish.
    result = await service.check_readiness(engine)

    # If the database is unavailable, tell the client
    # that the service is temporarily not ready.
    if result.status == "unavailable":
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE

    # Send the readiness result back to the client.
    return result
