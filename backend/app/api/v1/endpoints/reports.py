from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime

router = APIRouter()

# In-memory storage (would use PostgreSQL in production)
_reports = []


class DiseaseReportRequest(BaseModel):
    id: str
    cropType: str
    diseaseName: str
    confidence: float
    severity: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    gridId: Optional[str] = None
    timestamp: str
    metadata: Optional[dict] = None


class DiseaseReportResponse(BaseModel):
    id: str
    cropType: str
    diseaseName: str
    confidence: float
    severity: str
    latitude: Optional[float]
    longitude: Optional[float]
    gridId: Optional[str]
    timestamp: str
    receivedAt: str


@router.post("/")
async def create_report(report: DiseaseReportRequest):
    """
    Submit an anonymized disease report.
    
    Reports are aggregated for heatmap generation while preserving
    farmer privacy through grid-based anonymization.
    """
    # Validate severity
    if report.severity not in ['low', 'medium', 'high']:
        raise HTTPException(
            status_code=400,
            detail="Severity must be low, medium, or high"
        )
    
    # Store the report
    stored_report = {
        **report.dict(),
        "receivedAt": datetime.now().isoformat(),
    }
    _reports.append(stored_report)
    
    return {
        "message": "Report received successfully",
        "id": report.id,
        "receivedAt": stored_report["receivedAt"],
    }


@router.get("/")
async def list_reports(
    crop_type: Optional[str] = Query(default=None),
    disease_name: Optional[str] = Query(default=None),
    days: int = Query(default=30, ge=1, le=365),
    limit: int = Query(default=100, ge=1, le=1000),
):
    """
    List disease reports with optional filters.
    """
    filtered = _reports.copy()
    
    if crop_type:
        filtered = [r for r in filtered if r["cropType"] == crop_type]
    
    if disease_name:
        filtered = [r for r in filtered if r["diseaseName"] == disease_name]
    
    # Filter by days
    cutoff = datetime.now().timestamp() - (days * 86400)
    filtered = [
        r for r in filtered
        if datetime.fromisoformat(r["timestamp"]).timestamp() > cutoff
    ]
    
    # Apply limit
    filtered = filtered[-limit:]
    
    return {
        "reports": filtered,
        "total": len(filtered),
    }


@router.get("/stats")
async def get_report_stats(
    crop_type: Optional[str] = Query(default=None),
    days: int = Query(default=7, ge=1, le=90),
):
    """
    Get aggregated report statistics.
    """
    filtered = _reports.copy()
    
    if crop_type:
        filtered = [r for r in filtered if r["cropType"] == crop_type]
    
    # Filter by days
    cutoff = datetime.now().timestamp() - (days * 86400)
    filtered = [
        r for r in filtered
        if datetime.fromisoformat(r["timestamp"]).timestamp() > cutoff
    ]
    
    # Aggregate by disease
    disease_counts = {}
    for report in filtered:
        disease = report["diseaseName"]
        if disease not in disease_counts:
            disease_counts[disease] = {
                "count": 0,
                "severity_counts": {"low": 0, "medium": 0, "high": 0},
            }
        disease_counts[disease]["count"] += 1
        severity = report.get("severity", "low")
        disease_counts[disease]["severity_counts"][severity] += 1
    
    return {
        "totalReports": len(filtered),
        "diseaseStats": disease_counts,
        "periodDays": days,
    }
