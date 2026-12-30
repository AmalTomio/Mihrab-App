# Start with a small Linux system that already contains Python.
FROM python:3.13-slim AS builder

# Copy uv from its official Docker image.
# uv helps us install the Python packages our application needs.
COPY --from=ghcr.io/astral-sh/uv:0.13.9 /uv /uvx /bin/

# Tell Docker where our application files will be stored.
WORKDIR /app

# Tell uv to use the Python already installed in this container.
ENV UV_PYTHON_DOWNLOADS=never

# Copy the package list before copying our application code.
# Docker can reuse this step when our packages have not changed.
COPY pyproject.toml uv.lock ./

# Install the exact package versions recorded in uv.lock.
# We do not need development tools inside the runtime image.
RUN uv sync --locked --no-dev --no-install-project


# Start a fresh, small container for running the application.
# This keeps unnecessary building tools out of the final image.
FROM python:3.13-slim AS runtime

# Stop Python from creating unnecessary cache files.
ENV PYTHONDONTWRITEBYTECODE=1

# Show Python output immediately in the terminal.
ENV PYTHONUNBUFFERED=1

# Tell Linux where to find our installed Python packages.
ENV PATH="/app/.venv/bin:$PATH"

# Set the main folder for our application.
WORKDIR /app

# Create a normal user instead of running everything as an administrator.
# This helps protect the container if something goes wrong.
RUN groupadd --system mihrab \
    && useradd --system --gid mihrab mihrab

# Bring the installed Python packages into our final container.
COPY --from=builder /app/.venv /app/.venv

# Copy our actual backend code and database migration files.
COPY --chown=mihrab:mihrab app ./app
COPY --chown=mihrab:mihrab migrations ./migrations
COPY --chown=mihrab:mihrab alembic.ini ./

# Run the application using our normal user.
USER mihrab

# Tell Docker that the application listens on port 8000.
EXPOSE 8000

# Start our FastAPI server when the container starts.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]