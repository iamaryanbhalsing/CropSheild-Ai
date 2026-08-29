from fastapi import APIRouter, HTTPException, Query
from typing import Optional
import httpx
from datetime import datetime

router = APIRouter()

# Simple in-memory cache (would use Redis in production)
_weather_cache = {}
CACHE_TTL_SECONDS = 1800  # 30 minutes


@router.get("/{location}")
async def get_weather(
    location: str,
    latitude: Optional[float] = Query(default=20.5937, description="Latitude"),
    longitude: Optional[float] = Query(default=78.9629, description="Longitude"),
):
    """
    Proxy weather data from Open-Meteo API with caching.
    
    Returns current weather conditions including temperature, humidity,
    precipitation, and wind speed for risk prediction.
    """
    cache_key = f"{location}_{latitude}_{longitude}"
    
    # Check cache
    if cache_key in _weather_cache:
        cached = _weather_cache[cache_key]
        if (datetime.now() - cached["timestamp"]).seconds < CACHE_TTL_SECONDS:
            return cached["data"]
    
    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            response = await client.get(
                "https://api.open-meteo.com/v1/forecast",
                params={
                    "latitude": latitude,
                    "longitude": longitude,
                    "current": "temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code",
                    "timezone": "Asia/Kolkata",
                },
            )
            
            if response.status_code == 200:
                data = response.json()
                current = data.get("current", {})
                
                weather_code = current.get("weather_code", 0)
                condition = _map_weather_code(weather_code)
                
                result = {
                    "location": location,
                    "temperature": current.get("temperature_2m", 0),
                    "humidity": current.get("relative_humidity_2m", 0),
                    "rainfall": current.get("precipitation", 0),
                    "wind_speed": current.get("wind_speed_10m", 0),
                    "condition": condition,
                    "weather_code": weather_code,
                    "latitude": latitude,
                    "longitude": longitude,
                    "timestamp": datetime.now().isoformat(),
                    "source": "open-meteo",
                }
                
                # Cache the result
                _weather_cache[cache_key] = {
                    "data": result,
                    "timestamp": datetime.now(),
                }
                
                return result
            else:
                raise HTTPException(
                    status_code=response.status_code,
                    detail="Weather service unavailable",
                )
                
    except httpx.TimeoutException:
        raise HTTPException(
            status_code=504,
            detail="Weather service timeout",
        )
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Weather service error: {str(e)}",
        )


@router.get("/risk/{location}")
async def get_risk_assessment(
    location: str,
    latitude: Optional[float] = Query(default=20.5937),
    longitude: Optional[float] = Query(default=78.9629),
    disease_name: Optional[str] = Query(default=None),
):
    """
    Get weather-based risk assessment for a location.
    Optionally considers a specific disease for tailored risk.
    """
    weather = await get_weather(location, latitude, longitude)
    
    humidity = weather.get("humidity", 0)
    temperature = weather.get("temperature", 0)
    rainfall = weather.get("rainfall", 0)
    
    risk_score = 0.0
    risk_factors = []
    
    # Humidity risk
    if humidity > 80:
        risk_score += 0.3
        risk_factors.append(f"High humidity ({humidity}%)")
    elif humidity > 60:
        risk_score += 0.15
    elif humidity < 30:
        risk_score += 0.1
        risk_factors.append(f"Low humidity ({humidity}%)")
    
    # Temperature risk
    if temperature > 35:
        risk_score += 0.2
        risk_factors.append(f"High temperature ({temperature}°C)")
    elif temperature > 25:
        risk_score += 0.15
    elif temperature < 10:
        risk_score += 0.1
        risk_factors.append(f"Low temperature ({temperature}°C)")
    
    # Rainfall risk
    if rainfall > 10:
        risk_score += 0.2
        risk_factors.append(f"Heavy rainfall ({rainfall}mm)")
    elif rainfall > 5:
        risk_score += 0.1
    
    risk_score = min(risk_score, 1.0)
    
    if risk_score > 0.7:
        risk_level = "high"
    elif risk_score > 0.4:
        risk_level = "medium"
    else:
        risk_level = "low"
    
    return {
        "location": location,
        "risk_level": risk_level,
        "risk_score": risk_score,
        "risk_factors": risk_factors,
        "weather": weather,
        "timestamp": datetime.now().isoformat(),
    }


def _map_weather_code(code: int) -> str:
    """Map WMO weather code to condition string."""
    if code == 0:
        return "clear"
    if code <= 3:
        return "cloudy"
    if code <= 49:
        return "foggy"
    if code <= 59:
        return "drizzle"
    if code <= 69:
        return "rainy"
    if code <= 79:
        return "snowy"
    if code <= 82:
        return "rainy"
    if code <= 86:
        return "snowy"
    if code <= 99:
        return "stormy"
    return "unknown"
