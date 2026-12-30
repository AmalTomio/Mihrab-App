# Import tools for managing application startup and shutdown.
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

# Import our logging library and API framework.
import httpx
import structlog
from fastapi import FastAPI

# Import our application's routes, settings and database tools.
from app.api.v1.router import router as v1_router
from app.core.config import get_settings
from app.core.logging import configure_logging
from app.database.engine import create_database_engine
from app.modules.hijri.service import HijriService
from app.modules.locations.router import get_location_service
from app.modules.mosques.service import MosqueService
from app.modules.timetables.providers import (
    MuisTimetableProvider,
    WaktuTimetableProvider,
)
from app.modules.timetables.repository import TimetableRepository
from app.modules.timetables.service import TimetableService

# Load the application's settings.
settings = get_settings()

# Create a logger so we can record important events.
logger = structlog.get_logger(__name__)


# This function controls what happens when FastAPI
# starts running and when it shuts down.
@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:

    # Prepare our logging system.
    configure_logging(debug=settings.debug)

    # Create one database connection manager for this application.
    database_engine = create_database_engine(settings)

    # Save the engine so our API endpoints can reuse it.
    app.state.database_engine = database_engine

    try:
        # Tell the developer that our application has started.
        logger.info(
            "application_started",
            service=settings.app_name,
            version=settings.app_version,
            environment=settings.app_environment,
        )

        # Reuse one client for official schedules and close it when the app stops.
        async with httpx.AsyncClient(
            timeout=5.0,
            headers={
                "Accept": "application/json",
                "User-Agent": "Mihrab-Backend/0.1.0",
            },
        ) as client:
            app.state.timetable_service = TimetableService(
                TimetableRepository(database_engine),
                get_location_service(),
                WaktuTimetableProvider(client),
                MuisTimetableProvider(client),
            )
            app.state.hijri_service = HijriService(client)
            # A separate client for OpenStreetMap Overpass with its own bounded timeout.
            async with httpx.AsyncClient(
                timeout=httpx.Timeout(20.0, connect=5.0),
                headers={
                    "Accept": "application/json",
                    "User-Agent": "Mihrab-Backend/0.1.0 (prayer app; nearby mosques)",
                },
            ) as overpass_client:
                app.state.mosque_service = MosqueService(overpass_client)
                yield

    finally:
        # Close database connections when the application stops.
        # This prevents unused connections from being left open.
        await database_engine.dispose()

        # Record that the application has shut down.
        logger.info("application_stopped")


# Create the main FastAPI application.
app = FastAPI(
    title=settings.app_name,
    version=settings.app_version,
    description="Mihrab - Closer to every prayer.",
    debug=settings.debug,
    # Connect our startup and shutdown function.
    lifespan=lifespan,
    # Only show API documentation during debug mode.
    docs_url="/docs" if settings.debug else None,
    redoc_url="/redoc" if settings.debug else None,
    openapi_url="/openapi.json" if settings.debug else None,
)


# Register all version-one API endpoints.
app.include_router(
    v1_router,
    prefix=settings.api_v1_prefix,
)
