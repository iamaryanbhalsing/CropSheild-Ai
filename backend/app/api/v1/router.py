from fastapi import APIRouter

from app.api.v1.endpoints import diagnosis, reports, weather, heatmaps

api_router = APIRouter()

api_router.include_router(
    diagnosis.router,
    prefix="/diagnosis",
    tags=["diagnosis"],
)

api_router.include_router(
    reports.router,
    prefix="/reports",
    tags=["reports"],
)

api_router.include_router(
    weather.router,
    prefix="/weather",
    tags=["weather"],
)

api_router.include_router(
    heatmaps.router,
    prefix="/heatmaps",
    tags=["heatmaps"],
)
