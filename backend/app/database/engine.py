# Import tools that create asynchronous database connections.
from sqlalchemy.ext.asyncio import AsyncEngine, create_async_engine

# Import our application's settings.
from app.core.config import Settings


# Create the main connection manager for PostgreSQL.
# Other parts of the app will use it when they need database access.
def create_database_engine(settings: Settings) -> AsyncEngine:

    # Read the real database address from our protected settings.
    database_url = settings.database_url.get_secret_value()

    # Create an engine that manages database connections for us.
    return create_async_engine(
        database_url,
        # Check whether a connection still works before reusing it.
        pool_pre_ping=True,
        # Keep a small number of connections ready to be reused.
        pool_size=settings.database_pool_size,
        # Allow extra connections when the application gets busy.
        max_overflow=settings.database_max_overflow,
        # Stop waiting if a connection takes too long to become available.
        pool_timeout=settings.database_pool_timeout,
        # Avoid printing every SQL command into our application logs.
        echo=False,
        # Stop waiting if PostgreSQL takes too long to connect or answer.
        connect_args={
            "timeout": 5,
            "command_timeout": 5,
        },
    )
