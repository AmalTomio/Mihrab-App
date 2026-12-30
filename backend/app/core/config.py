# Import tools that help us find files and remember settings.
from functools import lru_cache
from pathlib import Path
from typing import Literal

# SecretStr helps prevent passwords from appearing when printed.
from pydantic import SecretStr

# These tools read and check the values inside our .env file.
from pydantic_settings import BaseSettings, SettingsConfigDict

# Find the main backend folder from this Python file.
BASE_DIR = Path(__file__).resolve().parents[2]


# This class is like a settings notebook for our backend.
class Settings(BaseSettings):
    # Basic information about our application.
    app_name: str = "Mihrab API"
    app_version: str = "0.1.0"

    # Only allow these three types of environments.
    app_environment: Literal[
        "development",
        "testing",
        "production",
    ] = "development"

    # Show extra information when we are developing.
    debug: bool = False

    # All version-one API addresses start with this path.
    api_v1_prefix: str = "/api/v1"

    # Store the address needed to connect to PostgreSQL.
    # SecretStr hides the password when we print the settings.
    database_url: SecretStr

    # Keep up to five regular database connections ready.
    database_pool_size: int = 5

    # Allow five extra connections when the app becomes busy.
    database_max_overflow: int = 5

    # Do not wait forever when all connections are busy.
    database_pool_timeout: int = 5

    # Tell Pydantic where our private settings are stored.
    model_config = SettingsConfigDict(
        env_file=BASE_DIR / ".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )


# Read the settings once and remember them for later use.
@lru_cache
def get_settings() -> Settings:
    return Settings()
