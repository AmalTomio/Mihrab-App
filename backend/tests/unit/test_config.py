import pytest
from pydantic import SecretStr, ValidationError

from app.core.config import Settings

# This is a pretend database address used only for testing.
# We do not need a real database to test application settings.
TEST_DATABASE_URL = "postgresql+asyncpg://test:test@localhost:5432/test"


# TEST 1: Make sure our application loads the expected settings.
def test_application_settings() -> None:
    # Create settings without reading our private .env file.
    settings = Settings(
        _env_file=None,
        app_name="Mihrab Test API",
        app_version="0.1.0",
        app_environment="testing",
        debug=False,
        database_url=SecretStr(TEST_DATABASE_URL),
    )

    # Check that each setting contains the expected value.
    assert settings.app_name == "Mihrab Test API"
    assert settings.app_version == "0.1.0"
    assert settings.app_environment == "testing"
    assert settings.debug is False


# TEST 2: Make sure sensitive information is hidden when printed.
def test_database_url_is_masked() -> None:
    settings = Settings(
        _env_file=None,
        database_url=SecretStr(TEST_DATABASE_URL),
    )

    # The real database address should not appear when printed.
    assert TEST_DATABASE_URL not in str(settings.database_url)

    # The application can still retrieve it when connecting.
    assert settings.database_url.get_secret_value() == TEST_DATABASE_URL


# TEST 3: Make sure incorrect settings are rejected.
def test_invalid_environment_is_rejected(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    # Pretend someone entered an environment name that is not allowed.
    monkeypatch.setenv("APP_ENVIRONMENT", "invalid")

    # We expect Pydantic to reject the incorrect information.
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            database_url=SecretStr(TEST_DATABASE_URL),
        )


# TEST 4: Make sure a missing database address is rejected.
def test_missing_database_url_is_rejected(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    # Temporarily remove the database address from the environment.
    monkeypatch.delenv("DATABASE_URL", raising=False)

    # The settings should fail because the database address is required.
    with pytest.raises(ValidationError) as error:
        Settings(_env_file=None)

    # Check that the missing database address caused a validation error.
    assert any(
        item["loc"] == ("database_url",) and item["type"] == "missing"
        for item in error.value.errors()
    )
