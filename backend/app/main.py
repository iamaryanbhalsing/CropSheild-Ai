from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from app.api.v1.router import api_router
from app.api.v1.endpoints import reports, heatmaps
from app.core.config import settings


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    print("CropShield AI Backend starting...")
    # Connect reports to heatmaps
    heatmaps.set_reports(reports._reports)
    yield
    # Shutdown
    print("CropShield AI Backend shutting down...")


app = FastAPI(
    title="CropShield AI",
    description="Detect Early. Treat Precisely. Farm Smarter.",
    version="1.0.0",
    lifespan=lifespan,
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# API Routes
app.include_router(api_router, prefix="/api/v1")


@app.get("/")
async def root():
    return {
        "name": "CropShield AI",
        "version": "1.0.0",
        "status": "running",
    }


@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "service": "cropshield-backend",
    }
