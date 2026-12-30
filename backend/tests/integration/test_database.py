import asyncio
import os
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncEngine

from app.core.config import get_settings
from app.database.engine import create_database_engine
from app.modules.health.service import HealthService

# Only run these tests when we specifically ask to test
# our real PostgreSQL database.
#
# This means our normal tests can still work without Docker.
pytestmark = pytest.mark.skipif(
    os.getenv("MIHRAB_RUN_DB_TESTS") != "1",
    reason="Real PostgreSQL testing is not enabled",
)


# This helper prepares a database connection manager for our tests.
# Think of it as borrowing a tool and returning it after using it.
#
# Its name does not start with test_, because this is a helper
# function and not an actual test.
@asynccontextmanager
async def _database_engine_context() -> AsyncIterator[AsyncEngine]:
    # Read the settings that contain our database address.
    settings = get_settings()

    # Create a temporary database connection manager.
    engine = create_database_engine(settings)

    try:
        # Allow the test to borrow and use this engine.
        yield engine

    finally:
        # Always close the database connections after testing.
        # This happens even if something goes wrong.
        await engine.dispose()


# TEST 1: Make sure Python can communicate with PostgreSQL.
def test_database_connection() -> None:
    # This function performs work that needs to wait for the database.
    async def run() -> None:
        # Borrow an engine and open a database connection.
        async with (
            _database_engine_context() as engine,
            engine.connect() as connection,
        ):
            # Ask PostgreSQL to return the number 1.
            result = await connection.execute(text("SELECT 1"))

            # Make sure PostgreSQL returned the correct answer.
            assert result.scalar_one() == 1

    # Start and finish the asynchronous work.
    asyncio.run(run())


# TEST 2: Make sure we are connected to the correct database.
def test_database_identity() -> None:
    async def run() -> None:
        async with (
            _database_engine_context() as engine,
            engine.connect() as connection,
        ):
            # Ask PostgreSQL which database we are using.
            result = await connection.execute(text("SELECT current_database()"))

            # The database should be named mihrab.
            assert result.scalar_one() == "mihrab"

    asyncio.run(run())


# TEST 3: Make sure database connections can be reused.
def test_database_connection_reuse() -> None:
    async def run() -> None:
        async with _database_engine_context() as engine:
            # Borrow our first database connection.
            async with engine.connect() as connection:
                # Every PostgreSQL connection has its own process ID.
                # Think of this ID as the connection's name tag.
                result = await connection.execute(text("SELECT pg_backend_pid()"))

                first_pid = result.scalar_one()

            # The first connection has returned to the connection pool.
            # Borrow another connection from the same pool.
            async with engine.connect() as connection:
                result = await connection.execute(text("SELECT pg_backend_pid()"))

                second_pid = result.scalar_one()

            # Matching IDs prove that the connection was reused
            # instead of unnecessarily creating a new one.
            assert first_pid == second_pid

    asyncio.run(run())


# TEST 4: Make sure a broken connection can be replaced.
def test_database_connection_recovery() -> None:
    async def run() -> None:
        async with _database_engine_context() as engine:
            # Borrow a working database connection.
            async with engine.connect() as connection:
                # Remember the connection's original process ID.
                result = await connection.execute(text("SELECT pg_backend_pid()"))

                original_pid = result.scalar_one()

                # Finish the current transaction before invalidating
                # the connection.
                await connection.rollback()

                # Tell SQLAlchemy that this connection is no longer
                # suitable for reuse.
                #
                # Only this test connection is affected.
                await connection.invalidate()

            # Ask SQLAlchemy for another working connection.
            async with engine.connect() as connection:
                result = await connection.execute(text("SELECT pg_backend_pid()"))

                replacement_pid = result.scalar_one()

                # Make sure the replacement connection can answer queries.
                result = await connection.execute(text("SELECT 1"))

                assert result.scalar_one() == 1

            # Different IDs prove the old connection was replaced.
            assert original_pid != replacement_pid

    asyncio.run(run())


# TEST 5: Make sure our health service can check real PostgreSQL.
def test_real_database_readiness() -> None:
    async def run() -> None:
        async with _database_engine_context() as engine:
            # Create the same health service used by our FastAPI backend.
            service = HealthService(get_settings())

            # Ask the service to check the real PostgreSQL database.
            response = await service.check_readiness(engine)

            # Both the service and database should report success.
            assert response.status == "ok"
            assert response.database == "connected"

    asyncio.run(run())
