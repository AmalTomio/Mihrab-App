from sqlalchemy import Column, Date, DateTime, Integer, String, Table, select
from sqlalchemy.dialects.postgresql import ARRAY, JSONB, insert
from sqlalchemy.ext.asyncio import AsyncEngine

from app.database.base import Base
from app.modules.timetables.schemas import AnnualTimetable, ProviderName

annual_timetables = Table(
    "annual_timetables",
    Base.metadata,
    Column("provider", String(32), primary_key=True),
    Column("region_key", String(8), primary_key=True),
    Column("year", Integer, primary_key=True),
    Column("fetched_at", DateTime(timezone=True), nullable=False),
    Column("covered_dates", ARRAY(Date), nullable=False),
    Column("payload", JSONB, nullable=False),
)


class TimetableRepository:
    def __init__(self, engine: AsyncEngine) -> None:
        self._engine = engine

    async def read(
        self,
        provider: ProviderName,
        region_key: str,
        year: int,
    ) -> AnnualTimetable | None:
        table = annual_timetables
        async with self._engine.connect() as connection:
            value = await connection.scalar(
                select(table.c.payload).where(
                    table.c.provider == provider,
                    table.c.region_key == region_key,
                    table.c.year == year,
                )
            )
        return None if value is None else AnnualTimetable.model_validate(value)

    async def save(self, snapshot: AnnualTimetable) -> bool:
        table = annual_timetables
        new = insert(table).values(
            provider=snapshot.provider,
            region_key=snapshot.zone_code or "SG",
            year=snapshot.year,
            fetched_at=snapshot.fetched_at,
            covered_dates=[day.date for day in snapshot.days],
            payload=snapshot.model_dump(mode="json"),
        )
        # Compare inside PostgreSQL so concurrent workers cannot erase dates or write older data.
        statement = new.on_conflict_do_update(
            index_elements=[table.c.provider, table.c.region_key, table.c.year],
            set_={
                "fetched_at": new.excluded.fetched_at,
                "covered_dates": new.excluded.covered_dates,
                "payload": new.excluded.payload,
            },
            where=(
                (table.c.fetched_at < new.excluded.fetched_at)
                & new.excluded.covered_dates.contains(table.c.covered_dates)
            ),
        ).returning(table.c.year)
        async with self._engine.begin() as connection:
            return await connection.scalar(statement) is not None
