# Import tools for working with dates and allowed values.
from datetime import datetime
from typing import Literal

# Pydantic checks that our API responses contain the correct information.
from pydantic import BaseModel


# Describe the response for our application health check.
class HealthResponse(BaseModel):
    # Tell the client that our application is running.
    status: Literal["ok"]

    # Identify our backend application.
    service: str

    # Show the current application version.
    version: str

    # Show when the health check happened.
    timestamp: datetime


# Describe the response for our database readiness check.
class ReadinessResponse(BaseModel):
    # Tell the client whether our application is ready.
    status: Literal["ok", "unavailable"]

    # Tell the client whether the database can be reached.
    database: Literal["connected", "unavailable"]

    # Show when we checked the database.
    timestamp: datetime
