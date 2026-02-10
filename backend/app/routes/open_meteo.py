import logging

from fastapi import APIRouter, HTTPException, Query

from app.models.open_meteo import ForecastResponse, DailyForecastResponse
from app.services import open_meteo

router = APIRouter()
logger = logging.getLogger(__name__)


def _parse_coordinate(value: str | None, name: str) -> float:
    if value is None:
        raise HTTPException(status_code=400, detail=f"{name}_required")
    try:
        return float(value)
    except (TypeError, ValueError):
        raise HTTPException(status_code=400, detail=f"{name}_invalid")


@router.get("/forecast", response_model=ForecastResponse)
async def forecast(
    lat: str | None = Query(None),
    lon: str | None = Query(None),
    timezone: str = "auto",
    hours: str | None = Query(None),
):
    latitude = _parse_coordinate(lat, "lat")
    longitude = _parse_coordinate(lon, "lon")
    parsed_hours = 24
    if hours is not None:
        try:
            parsed_hours = int(hours)
        except (TypeError, ValueError):
            raise HTTPException(status_code=400, detail="hours_invalid")
        parsed_hours = max(1, min(parsed_hours, 48))
    try:
        return await open_meteo.fetch_current_conditions(
            latitude,
            longitude,
            timezone,
            parsed_hours,
        )
    except open_meteo.UpstreamError as exc:
        logger.warning(
            "forecast_upstream_error",
            extra={
                "lat": latitude,
                "lon": longitude,
                "timezone": timezone,
                "hours": parsed_hours,
                "error": str(exc),
                "details": exc.details,
            },
        )
        raise HTTPException(status_code=502, detail="upstream_unavailable")

@router.get("/daily-forecast", response_model=DailyForecastResponse)
async def daily_forecast(
    lat: str | None = Query(None),
    lon: str | None = Query(None),
    timezone: str = "auto",
):
    latitude = _parse_coordinate(lat, "lat")
    longitude = _parse_coordinate(lon, "lon")
    try:
        return await open_meteo.fetch_daily_forecast(latitude, longitude, timezone)
    except open_meteo.UpstreamError as exc:
        logger.warning(
            "daily_forecast_upstream_error",
            extra={"lat": latitude, "lon": longitude, "error": str(exc)}
        )
        raise HTTPException(status_code=502, detail="upstream_unavailable")
