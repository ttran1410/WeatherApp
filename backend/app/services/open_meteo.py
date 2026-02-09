import httpx
import os
from typing import List

from pydantic import ValidationError

from app.models.forecast import ForecastCurrent, ForecastResponse, DailyForecastDay, DailyForecastResponse
def _get_daily_forecast_base_url() -> str:
    base_url = os.getenv("DAILY_FORECAST_BASE_URL")
    if not base_url:
        raise ValueError("DAILY_FORECAST_BASE_URL is not set")
    return base_url

def _get_daily_forecast_timeout() -> float:
    timeout_value = os.getenv("DAILY_FORECAST_TIMEOUT_SECONDS")
    if not timeout_value:
        raise ValueError("DAILY_FORECAST_TIMEOUT_SECONDS is not set")
    try:
        return float(timeout_value)
    except ValueError as exc:
        raise ValueError("DAILY_FORECAST_TIMEOUT_SECONDS must be a number") from exc
async def fetch_daily_forecast(
    latitude: float,
    longitude: float,
    timezone: str = "auto",
) -> DailyForecastResponse:
    url = _get_daily_forecast_base_url()
    timeout = httpx.Timeout(_get_daily_forecast_timeout())
    params = {
        "latitude": latitude,
        "longitude": longitude,
        "timezone": timezone or "auto",
        "forecast_days": 10,
        "daily": "temperature_2m_max,temperature_2m_min,weather_code,relative_humidity_2m_max,wind_speed_10m_max",
    }
    async with httpx.AsyncClient(timeout=timeout) as client:
        response = await client.get(url, params=params)
        if response.status_code != 200:
            raise UpstreamError(f"Open-Meteo error: {response.status_code}")
        try:
            data = response.json()
        except ValueError as exc:
            raise UpstreamError("Open-Meteo response invalid") from exc
        daily_data = data.get("daily")
        if not daily_data or not isinstance(daily_data, dict):
            raise UpstreamError("Open-Meteo response missing or invalid daily block")
        # Extract columns
        dates = daily_data.get("time")
        tmin = daily_data.get("temperature_2m_min")
        tmax = daily_data.get("temperature_2m_max")
        wcode = daily_data.get("weather_code")
        humidity = daily_data.get("relative_humidity_2m_max")
        wind_speed = daily_data.get("wind_speed_10m_max")
        if not all([dates, tmin, tmax, wcode, humidity, wind_speed]):
            raise UpstreamError("Open-Meteo daily block missing required fields")
        days = []
        for i in range(len(dates)):
            try:
                days.append(DailyForecastDay(
                    date=dates[i],
                    temperature_min=tmin[i],
                    temperature_max=tmax[i],
                    weather_code=wcode[i],
                    humidity=humidity[i],
                    wind_speed=wind_speed[i],
                ))
            except (ValidationError, IndexError, TypeError) as exc:
                raise UpstreamError(f"Daily forecast parse error: {exc}")
        return DailyForecastResponse(daily=days)
from app.models.geocoding import GeocodingResult


class UpstreamError(Exception):
    pass


def _get_base_url() -> str:
    base_url = os.getenv("GEOCODING_BASE_URL")
    if not base_url:
        raise ValueError("GEOCODING_BASE_URL is not set")
    return base_url


def _get_timeout() -> float:
    timeout_value = os.getenv("GEOCODING_TIMEOUT_SECONDS")
    if not timeout_value:
        raise ValueError("GEOCODING_TIMEOUT_SECONDS is not set")
    try:
        return float(timeout_value)
    except ValueError as exc:
        raise ValueError("GEOCODING_TIMEOUT_SECONDS must be a number") from exc


def _get_forecast_base_url() -> str:
    base_url = os.getenv("FORECAST_BASE_URL")
    if not base_url:
        raise ValueError("FORECAST_BASE_URL is not set")
    return base_url


def _get_forecast_timeout() -> float:
    timeout_value = os.getenv("FORECAST_TIMEOUT_SECONDS")
    if not timeout_value:
        raise ValueError("FORECAST_TIMEOUT_SECONDS is not set")
    try:
        return float(timeout_value)
    except ValueError as exc:
        raise ValueError("FORECAST_TIMEOUT_SECONDS must be a number") from exc


async def search_geocoding(query: str, count: int = 10) -> List[GeocodingResult]:
    url = _get_base_url()
    timeout = httpx.Timeout(_get_timeout())
    async with httpx.AsyncClient(timeout=timeout) as client:
        response = await client.get(url, params={"name": query, "count": count})
        if response.status_code != 200:
            raise UpstreamError(f"Open-Meteo error: {response.status_code}")
        data = response.json()
        raw_results = data.get("results", []) or []
        return [
            GeocodingResult(
                id=item.get("id"),
                name=item.get("name"),
                country=item.get("country"),
                admin1=item.get("admin1"),
                latitude=item.get("latitude"),
                longitude=item.get("longitude"),
            )
            for item in raw_results
        ]


async def fetch_current_conditions(
    latitude: float,
    longitude: float,
    timezone: str = "auto",
) -> ForecastResponse:
    url = _get_forecast_base_url()
    timeout = httpx.Timeout(_get_forecast_timeout())
    params = {
        "latitude": latitude,
        "longitude": longitude,
        "timezone": timezone or "auto",
        "current": "temperature_2m,weather_code,wind_speed_10m,wind_direction_10m,relative_humidity_2m,is_day",
    }
    async with httpx.AsyncClient(timeout=timeout) as client:
        response = await client.get(url, params=params)
        if response.status_code != 200:
            raise UpstreamError(f"Open-Meteo error: {response.status_code}")
        try:
            data = response.json()
        except ValueError as exc:
            raise UpstreamError("Open-Meteo response invalid") from exc
        current = data.get("current") or {}
        if not current:
            raise UpstreamError("Open-Meteo response missing current block")
        try:
            return ForecastResponse(
                latitude=data.get("latitude", latitude),
                longitude=data.get("longitude", longitude),
                timezone=data.get("timezone", timezone or "auto"),
                current=ForecastCurrent(
                    time=current.get("time"),
                    temperature=current.get("temperature_2m"),
                    weather_code=current.get("weather_code"),
                    wind_speed=current.get("wind_speed_10m"),
                    wind_direction=current.get("wind_direction_10m"),
                    humidity=current.get("relative_humidity_2m"),
                    is_day=current.get("is_day"),
                ),
            )
        except (TypeError, ValueError, ValidationError) as exc:
            raise UpstreamError("Open-Meteo response invalid") from exc
