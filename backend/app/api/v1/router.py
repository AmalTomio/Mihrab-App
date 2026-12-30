from fastapi import APIRouter

from app.modules.health.router import router as health_router

# Import the API endpoints related to locations.
from app.modules.hijri.router import router as hijri_router
from app.modules.locations.router import router as locations_router
from app.modules.mosques.router import router as mosques_router
from app.modules.timetables.router import router as timetables_router

router = APIRouter()

router.include_router(health_router)
router.include_router(locations_router)
router.include_router(timetables_router)
router.include_router(mosques_router)
router.include_router(hijri_router)
