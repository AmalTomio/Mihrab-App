# Import tools for running asynchronous Python code.
import asyncio
from logging.config import fileConfig

# Import Alembic and SQLAlchemy migration tools.
from alembic import context
from sqlalchemy import Connection, pool
from sqlalchemy.ext.asyncio import create_async_engine

# Import our application settings and database model foundation.
from app.core.config import get_settings
from app.modules.timetables.repository import annual_timetables

# Read Alembic's own configuration file.
config = context.config

# Prepare Alembic's logging system.
if config.config_file_name is not None:
    fileConfig(config.config_file_name)

# Read the database address from our private application settings.
settings = get_settings()
database_url = settings.database_url.get_secret_value()

# Tell Alembic where our database table blueprints are stored.
# Future database models must be imported so Alembic can see them.
target_metadata = annual_timetables.metadata


# Prepare SQL migration commands without connecting to PostgreSQL.
# This is useful when we want to inspect SQL before running it.
def run_migrations_offline() -> None:

    context.configure(
        url=database_url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
        compare_type=True,
    )

    # Group migration changes into a database transaction.
    with context.begin_transaction():
        context.run_migrations()


# Apply migrations using an existing database connection.
def do_run_migrations(connection: Connection) -> None:

    context.configure(
        connection=connection,
        target_metadata=target_metadata,
        compare_type=True,
    )

    # Run the database changes together in a transaction.
    with context.begin_transaction():
        context.run_migrations()


# Open an asynchronous connection for running database migrations.
async def run_async_migrations() -> None:

    # Migrations are short-lived tasks, so we do not need
    # to keep a pool of database connections open.
    connectable = create_async_engine(
        database_url,
        poolclass=pool.NullPool,
    )

    try:
        # Connect to PostgreSQL and execute the migrations.
        async with connectable.connect() as connection:
            await connection.run_sync(do_run_migrations)

    finally:
        # Close the database engine when the migrations finish.
        await connectable.dispose()


# Start the asynchronous migration process.
def run_migrations_online() -> None:
    asyncio.run(run_async_migrations())


# Choose whether to generate SQL only or connect to PostgreSQL.
if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
