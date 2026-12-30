# Import a tool that tells Python what type of object we expect.
from typing import cast

# Request gives us access to the running FastAPI application.
from fastapi import Request

# AsyncEngine represents our asynchronous database connection manager.
from sqlalchemy.ext.asyncio import AsyncEngine


# Give an API endpoint access to the application's database engine.
# We reuse the same engine instead of creating a new one every time.
def get_database_engine(request: Request) -> AsyncEngine:

    # Retrieve the database engine saved when FastAPI started.
    return cast(
        AsyncEngine,
        request.app.state.database_engine,
    )
