from fastapi import APIRouter, HTTPException, Query
from typing import Optional, List
from datetime import datetime, timedelta
import math

router = APIRouter()

# Reference to reports (would use database in production)
_reports = []


def set_reports(reports_list):
    """Set reference to reports list."""
    global _reports
    _reports = reports_list


def haversine_distance(lat1, lon1, lat2, lon2):
    """Calculate distance between two points in km."""
    R = 6371  # Earth's radius in km
    
    lat1_rad = math.radians(lat1)
    lat2_rad = math.radians(lat2)
    dlat = math.radians(lat2 - lat1)
    dlon = math.radians(lon2 - lon1)
    
    a = math.sin(dlat/2)**2 + math.cos(lat1_rad) * math.cos(lat2_rad) * math.sin(dlon/2)**2
    c = 2 * math.asin(math.sqrt(a))
    
    return R * c


@router.get("/")
async def get_heatmap_data(
    crop_type: Optional[str] = Query(default=None),
    disease_name: Optional[str] = Query(default=None),
    days: int = Query(default=30, ge=1, le=365),
):
    """
    Get heatmap data for visualization.
    
    Returns aggregated disease reports by grid cell for
    rendering on a map.
    """
    filtered = _reports.copy()
    
    if crop_type:
        filtered = [r for r in filtered if r.get("cropType") == crop_type]
    
    if disease_name:
        filtered = [r for r in filtered if r.get("diseaseName") == disease_name]
    
    # Filter by days
    cutoff = datetime.now().timestamp() - (days * 86400)
    filtered = [
        r for r in filtered
        if datetime.fromisoformat(r["timestamp"]).timestamp() > cutoff
    ]
    
    # Aggregate by grid cell
    grid_cells = {}
    for report in filtered:
        grid_id = report.get("gridId")
        if not grid_id:
            continue
            
        if grid_id not in grid_cells:
            grid_cells[grid_id] = {
                "gridId": grid_id,
                "latitude": report.get("latitude"),
                "longitude": report.get("longitude"),
                "reports": [],
                "count": 0,
                "severityCounts": {"low": 0, "medium": 0, "high": 0},
                "diseases": {},
            }
        
        cell = grid_cells[grid_id]
        cell["count"] += 1
        severity = report.get("severity", "low")
        cell["severityCounts"][severity] += 1
        
        disease = report.get("diseaseName", "Unknown")
        if disease not in cell["diseases"]:
            cell["diseases"][disease] = 0
        cell["diseases"][disease] += 1
    
    # Convert to list and calculate intensity
    heatmap_data = []
    max_count = max([c["count"] for c in grid_cells.values()] or [1])
    
    for cell in grid_cells.values():
        cell["intensity"] = cell["count"] / max_count
        # Remove raw reports for response
        del cell["reports"]
        heatmap_data.append(cell)
    
    return {
        "heatmap": heatmap_data,
        "totalCells": len(heatmap_data),
        "totalReports": len(filtered),
        "periodDays": days,
    }


@router.get("/alerts")
async def get_nearby_alerts(
    latitude: float = Query(..., description="User latitude"),
    longitude: float = Query(..., description="User longitude"),
    radius: float = Query(default=50, ge=1, le=200, description="Search radius in km"),
    crop_type: Optional[str] = Query(default=None),
):
    """
    Get nearby outbreak alerts for a location.
    
    Returns aggregated disease reports within the specified radius
    that may indicate an outbreak.
    """
    cutoff = (datetime.now() - timedelta(days=14)).timestamp()
    
    # Filter recent reports
    recent_reports = [
        r for r in _reports
        if datetime.fromisoformat(r["timestamp"]).timestamp() > cutoff
        and r.get("latitude") is not None
        and r.get("longitude") is not None
    ]
    
    if crop_type:
        recent_reports = [r for r in recent_reports if r.get("cropType") == crop_type]
    
    # Group by disease in nearby area
    nearby_diseases = {}
    for report in recent_reports:
        dist = haversine_distance(
            latitude, longitude,
            report["latitude"], report["longitude"]
        )
        
        if dist <= radius:
            disease = report.get("diseaseName", "Unknown")
            if disease not in nearby_diseases:
                nearby_diseases[disease] = {
                    "diseaseName": disease,
                    "cropType": report.get("cropType"),
                    "reports": [],
                    "minDistance": float('inf'),
                    "centerLat": 0,
                    "centerLon": 0,
                }
            
            entry = nearby_diseases[disease]
            entry["reports"].append(report)
            entry["minDistance"] = min(entry["minDistance"], dist)
            entry["centerLat"] += report["latitude"]
            entry["centerLon"] += report["longitude"]
    
    # Calculate alerts
    alerts = []
    for disease, data in nearby_diseases.items():
        count = len(data["reports"])
        if count < 2:  # Need at least 2 reports for an alert
            continue
        
        # Calculate average location
        avg_lat = data["centerLat"] / count
        avg_lon = data["centerLon"] / count
        
        # Determine severity based on count
        if count >= 5:
            severity = "high"
        elif count >= 3:
            severity = "medium"
        else:
            severity = "low"
        
        # Find most recent report
        latest = max(data["reports"], key=lambda r: r["timestamp"])
        
        alerts.append({
            "id": f"alert_{disease}_{data['cropType']}",
            "cropType": data["cropType"],
            "diseaseName": disease,
            "severity": severity,
            "reportCount": count,
            "latitude": avg_lat,
            "longitude": avg_lon,
            "lastReported": latest["timestamp"],
            "distanceKm": data["minDistance"],
        })
    
    # Sort by distance
    alerts.sort(key=lambda a: a["distanceKm"])
    
    return {
        "alerts": alerts,
        "total": len(alerts),
        "searchRadius": radius,
    }


@router.get("/region/{region_id}")
async def get_region_heatmap(region_id: str):
    """Get heatmap for a specific region."""
    # Filter reports by grid region
    region_reports = [
        r for r in _reports
        if r.get("gridId", "").startswith(region_id)
    ]
    
    return {
        "regionId": region_id,
        "reportCount": len(region_reports),
        "reports": region_reports[:100],  # Limit response size
    }
