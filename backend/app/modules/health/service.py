# Import tools for controlling waiting time and reading the clock.
import asyncio
from datetime import UTC, datetime

# Import tools for logging and database queries.
import structlog
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.ext.asyncio import AsyncEngine

# Import our settings and API response blueprints.
from app.core.config import Settings
from app.modules.health.schemas import (
    HealthResponse,
    ReadinessResponse,
)

# Create a logger for our health service.
logger = structlog.get_logger(__name__)


# This class contains the work needed to check application health.
class HealthService:
    # Remember the application settings when the service is created.
    def __init__(self, settings: Settings) -> None:
        self.settings = settings

    # Check whether FastAPI is running.
    # We do not need a database connection for this check.
    def check_liveness(self) -> HealthResponse:

        return HealthResponse(
            status="ok",
            service=self.settings.app_name,
            version=self.settings.app_version,
            timestamp=datetime.now(UTC),
        )

    # Check whether PostgreSQL is working.
    # This function waits for a real answer from the database.
    async def check_readiness(
        self,
        engine: AsyncEngine,
    ) -> ReadinessResponse:

        try:
            # Give the entire database check up to five seconds.
            async with asyncio.timeout(5):
                # Borrow a database connection from the connection pool.
                async with engine.connect() as connection:
                    # Ask PostgreSQL to return the number 1.
                    # This small query proves that the database responds.
                    await connection.execute(text("SELECT 1"))

            # The database answered successfully.
            return ReadinessResponse(
                status="ok",
                database="connected",
                timestamp=datetime.now(UTC),
            )

        except (SQLAlchemyError, OSError, TimeoutError) as error:
            # Record the kind of problem without exposing passwords
            # or private database connection information.
            logger.warning(
                "database_readiness_failed",
                error_type=type(error).__name__,
            )

            # Tell the client that the database is unavailable.
            return ReadinessResponse(
                status="unavailable",
                database="unavailable",
                timestamp=datetime.now(UTC),
            )
