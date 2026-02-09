import logging

from fastapi import APIRouter, HTTPException, Query

from app.models.forecast import ForecastResponse
from app.services.open_meteo import UpstreamError, fetch_current_conditions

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
):
    latitude = _parse_coordinate(lat, "lat")
    longitude = _parse_coordinate(lon, "lon")
    try:
        return await fetch_current_conditions(latitude, longitude, timezone)
    except UpstreamError as exc:
        logger.warning(
            "forecast_upstream_error",
            extra={"latitude": latitude, "longitude": longitude, "error": str(exc)},
        )
        raise HTTPException(status_code=502, detail="upstream_unavailable")