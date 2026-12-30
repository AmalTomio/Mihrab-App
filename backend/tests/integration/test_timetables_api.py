import asyncio
import os
from datetime import UTC, date, datetime, timedelta
from zoneinfo import ZoneInfo

import httpx
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.core.config import get_settings
from app.database.engine import create_database_engine
from app.modules.locations.providers.waktu_solat import WaktuSolatProvider
from app.modules.locations.service import LocationService
from app.modules.timetables.providers import (
    MUIS_2027,
    InvalidTimetable,
    MuisTimetableProvider,
    WaktuTimetableProvider,
)
from app.modules.timetables.repository import TimetableRepository
from app.modules.timetables.router import get_timetable_service, router
from app.modules.timetables.schemas import AnnualTimetable, TimetableDay
from app.modules.timetables.service import TimetableService

YEAR = datetime.now(ZoneInfo("Asia/Kuala_Lumpur")).year
ZONE = "TST01"  # Test-only zone code.
DATASET = "d_0123456789abcdef0123456789abcdef"
CALENDAR = "/prayer-times/calendar"


def test_2027_standalone_muis_dataset_precedes_the_collection():
    async def main():
        def upstream(request):
            assert request.url.params["resource_id"] == MUIS_2027
            assert request.url.params["q"] == '{"Date": "2027"}'
            return httpx.Response(
                200,
                json={
                    "success": True,
                    "result": {
                        "resource_id": MUIS_2027,
                        "total": 1,
                        "records": [
                            {
                                "Date": "2027-01-01",
                                "Subuh": "05:44",
                                "Syuruk": "07:08",
                                "Zohor": "13:10",
                                "Asar": "16:34",
                                "Maghrib": "19:10",
                                "Isyak": "20:25",
                            }
                        ],
                    },
                },
            )

        async with httpx.AsyncClient(transport=httpx.MockTransport(upstream)) as client:
            schedule = await MuisTimetableProvider(client).download(2027, None)
            assert schedule.days[0].date == date(2027, 1, 1)
            assert schedule.days[0].maghrib == "19:10:00"
            assert MUIS_2027 in schedule.source_url

    asyncio.run(main())


class MemoryStore:
    def __init__(self) -> None:
        self.snapshot = None

    async def read(self, provider, region_key, year):
        return self.snapshot

    async def save(self, snapshot):
        self.snapshot = snapshot
        return True


class FixtureUpstream:
    def __init__(self):
        self.mode = "ok"
        self.month_calls = 0

    def __call__(self, request: httpx.Request):
        path = request.url.path
        if path == "/zones":
            return httpx.Response(
                200,
                json=[
                    {"jakimCode": ZONE, "negeri": "Test", "daerah": "Test district"},
                    {
                        "jakimCode": "TST02",
                        "negeri": "Test",
                        "daerah": "Other district",
                    },
                ],
            )
        if path == "/v2/public/api/collections/2312/metadata":
            return httpx.Response(
                200,
                json={
                    "code": 0,
                    "data": {
                        "collectionMetadata": {
                            "collectionId": "2312",
                            "managedBy": "Majlis Ugama Islam Singapura",
                            "childDatasets": [DATASET],
                        }
                    },
                },
            )
        if path == "/api/action/datastore_search":
            assert request.url.params["q"] == f'{{"Date": "{YEAR}"}}'
            dataset = request.url.params["resource_id"]
            if dataset == MUIS_2027:
                return httpx.Response(
                    200,
                    json={
                        "success": True,
                        "result": {
                            "resource_id": dataset,
                            "total": 0,
                            "records": [],
                        },
                    },
                )
            rows = [
                {
                    "Date": f"{YEAR}-01-01",
                    "Subuh": "05:55",
                    "Syuruk": "07:02",
                    "Zohor": "13:10",
                    "Asar": "16:29",
                    "Maghrib": "19:08",
                    "Isyak": "20:20",
                }
            ]
            if self.mode == "wrong-id":
                return httpx.Response(
                    200,
                    json={
                        "success": True,
                        "result": {
                            "resource_id": "another",
                            "total": 1,
                            "records": rows,
                        },
                    },
                )
            if self.mode == "missing":
                rows = []
            return httpx.Response(
                200,
                json={
                    "success": True,
                    "result": {
                        "resource_id": DATASET,
                        "total": len(rows),
                        "records": rows,
                    },
                },
            )
        assert path in {f"/v2/solat/{ZONE}", "/v2/solat/TST02"}
        self.month_calls += 1
        if self.mode == "error":
            return httpx.Response(503)
        if self.mode == "bad-json":
            return httpx.Response(200, content=b"{")
        month = int(request.url.params["month"])
        if self.mode == "missing" or month > 1:
            return httpx.Response(
                404, json={"message": f"No data found for zone: {ZONE} for JAN/{YEAR}"}
            )
        date_offset = 1 if self.mode == "wrong-date" else 0
        midnight = datetime(
            YEAR, month, 1 + date_offset, tzinfo=ZoneInfo("Asia/Kuala_Lumpur")
        )
        hours = {
            "imsak": 5,
            "fajr": 6,
            "syuruk": 7,
            "dhuha": 8,
            "dhuhr": 13,
            "asr": 16,
            "maghrib": 19,
            "isha": 20,
        }
        row = {
            name: int((midnight + timedelta(hours=hour)).timestamp())
            for name, hour in hours.items()
        }
        row.update({"day": 1, "hijri": "1448-08-01"})
        if self.mode == "unordered":
            row["fajr"] = row["isha"]
        rows = [row, row] if self.mode == "duplicate" else [row]
        return httpx.Response(
            200,
            json={
                "zone": "TST02" if self.mode == "wrong-zone" else ZONE,
                "year": YEAR + 1 if self.mode == "wrong-year" else YEAR,
                "month_number": month,
                "prayers": rows,
            },
        )


@pytest.fixture
def setup():
    upstream = FixtureUpstream()
    http_client = httpx.AsyncClient(transport=httpx.MockTransport(upstream))
    store = MemoryStore()
    service = TimetableService(
        store,
        LocationService(
            WaktuSolatProvider(transport=httpx.MockTransport(upstream)),
        ),
        WaktuTimetableProvider(http_client),
        MuisTimetableProvider(http_client),
    )
    app = FastAPI()
    app.include_router(router)
    app.dependency_overrides[get_timetable_service] = lambda: service
    with TestClient(app) as client:
        yield client, upstream, store
    asyncio.run(http_client.aclose())


def malaysia(client, *, zone=ZONE, year=YEAR):
    return client.get(
        CALENDAR, params={"country_code": "MY", "zone_code": zone, "year": year}
    )


def singapore(client):
    return client.get(CALENDAR, params={"country_code": "SG", "year": YEAR})


def test_malaysia_partial_schedule_is_valid_and_cached(setup):
    client, upstream, _ = setup
    first = malaysia(client)
    assert first.status_code == 200
    annual = first.json()
    assert annual["authority"] == "JAKIM"
    assert annual["timezone"] == "Asia/Kuala_Lumpur"
    assert not annual["complete"]
    assert not annual["stale"]
    assert annual["days"][0]["date"] == f"{YEAR}-01-01"
    assert annual["days"][0]["fajr"] == "06:00:00"
    assert annual["days"][0]["hijri_date"] == "1448-08-01"
    assert upstream.month_calls == 12
    assert malaysia(client).json() == annual
    assert upstream.month_calls == 12


@pytest.mark.parametrize(
    "mode",
    ["wrong-date", "wrong-zone", "wrong-year", "duplicate", "unordered", "bad-json"],
)
def test_malaysian_provider_validation(setup, mode):
    client, upstream, store = setup
    upstream.mode = mode
    assert malaysia(client).status_code == 502
    assert store.snapshot is None


@pytest.mark.parametrize(("mode", "status"), [("error", 503), ("missing", 404)])
def test_unavailable_without_cache(setup, mode, status):
    client, upstream, _ = setup
    upstream.mode = mode
    assert malaysia(client).status_code == status
    if mode == "missing":
        calls = upstream.month_calls
        assert malaysia(client).status_code == 404
        assert upstream.month_calls == calls


@pytest.mark.parametrize("mode", ["error", "missing", "wrong-year"])
def test_stale_cache_preserved(setup, mode):
    client, upstream, store = setup
    assert malaysia(client).status_code == 200
    assert store.snapshot is not None
    store.snapshot = store.snapshot.model_copy(
        update={"fetched_at": datetime.now(UTC) - timedelta(days=2)}
    )
    saved = store.snapshot
    upstream.mode = mode
    result = malaysia(client)
    assert result.status_code == 200
    assert result.json()["stale"]
    assert result.json()["days"] == saved.model_dump(mode="json")["days"]
    assert store.snapshot == saved


def test_muis_discovers_an_official_national_schedule(setup):
    client, _, _ = setup
    result = singapore(client)
    assert result.status_code == 200
    data = result.json()
    assert data["source_url"] == f"https://data.gov.sg/datasets/{DATASET}/view"
    assert data["authority"] == "MUIS"
    assert data["zone_code"] is None
    assert data["days"][0]["dhuhr"] == "13:10:00"
    assert data["days"][0]["hijri_date"] is None


def test_muis_rejects_different_resource_id(setup):
    client, upstream, _ = setup
    upstream.mode = "wrong-id"
    assert singapore(client).status_code == 502


def test_scope_bounds_and_zone_applicability(setup):
    client, upstream, _ = setup
    assert (
        client.get(CALENDAR, params={"country_code": "MY", "year": YEAR}).status_code
        == 422
    )
    assert (
        client.get(
            CALENDAR, params={"country_code": "SG", "zone_code": ZONE, "year": YEAR}
        ).status_code
        == 422
    )
    assert malaysia(client, zone="ZZZ99").status_code == 404
    assert malaysia(client, year=YEAR + 2).status_code == 404
    assert upstream.month_calls == 0


def test_retired_selangor_zone_is_unavailable_from_2027(setup):
    client, upstream, _ = setup
    assert malaysia(client, zone="SGR01", year=2027).status_code == 404
    assert upstream.month_calls == 0


def test_malaysia_accepts_leap_day_and_rejects_impossible_dates():
    async def run():
        async def response(request):
            day = datetime(2028, 2, 29, tzinfo=ZoneInfo("Asia/Kuala_Lumpur"))
            row = {
                key: int((day + timedelta(hours=value)).timestamp())
                for key, value in {
                    "fajr": 5,
                    "dhuhr": 13,
                    "asr": 16,
                    "maghrib": 19,
                    "isha": 20,
                }.items()
            }
            row["day"] = 29
            year, month = (
                int(request.url.params["year"]),
                int(request.url.params["month"]),
            )
            if month != 2:
                return httpx.Response(404)
            return httpx.Response(
                200,
                json={
                    "zone": ZONE,
                    "year": year,
                    "month_number": month,
                    "prayers": [row],
                },
            )

        async with httpx.AsyncClient(transport=httpx.MockTransport(response)) as client:
            provider = WaktuTimetableProvider(client)
            result = await provider.download(2028, ZONE)
            assert result.days[0].date == date(2028, 2, 29)
            with pytest.raises(InvalidTimetable):
                await provider.download(2027, ZONE)

    asyncio.run(run())


@pytest.mark.skipif(
    os.getenv("MIHRAB_RUN_DB_TESTS") != "1", reason="Real PostgreSQL tests disabled"
)
def test_postgres_preserves_coverage_on_concurrent_refresh():
    async def run():
        engine = create_database_engine(get_settings())
        region = "TST99"
        try:
            # Roll back fixtures at the end even when a test assertion fails.
            async with engine.begin() as connection:
                from app.modules.timetables.repository import annual_timetables

                await connection.execute(
                    annual_timetables.delete().where(
                        annual_timetables.c.region_key == region
                    )
                )
            repository = TimetableRepository(engine)
            day = TimetableDay(
                date=date(YEAR, 1, 1),
                fajr="05:00:00",
                dhuhr="13:00:00",
                asr="16:00:00",
                maghrib="19:00:00",
                isha="20:00:00",
            )
            second = day.model_copy(update={"date": date(YEAR, 1, 2)})
            now = datetime.now(UTC)
            first = AnnualTimetable(
                country_code="MY",
                zone_code=region,
                year=YEAR,
                timezone="Asia/Kuala_Lumpur",
                authority="JAKIM",
                provider="waktu_solat",
                source_url="https://www.e-solat.gov.my/",
                fetched_at=now,
                complete=False,
                days=(day, second),
            )
            assert await repository.save(first)
            newer = first.model_copy(update={"fetched_at": now + timedelta(seconds=1)})
            incomplete = first.model_copy(
                update={"days": (day,), "fetched_at": now + timedelta(seconds=2)}
            )
            outcomes = await asyncio.gather(
                repository.save(newer), repository.save(incomplete)
            )
            assert outcomes == [True, False]
            assert await repository.read("waktu_solat", region, YEAR) == newer
        finally:
            async with engine.begin() as connection:
                await connection.execute(
                    annual_timetables.delete().where(
                        annual_timetables.c.region_key == region
                    )
                )
            await engine.dispose()

    asyncio.run(run())
