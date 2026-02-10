import httpx
import os
from datetime import datetime

from pydantic import ValidationError

from app.models.open_meteo import (
    DailyForecastDay,
    DailyForecastResponse,
    ForecastCurrent,
    ForecastHourlyPoint,
    ForecastResponse,
)

_HOURLY_FIELD_MAP = {
    "time": "time",
    "temperature_2m": "temperature",
    "weather_code": "weather_code",
    "precipitation_probability": "precipitation_probability",
    "wind_speed_10m": "wind_speed",
    "is_day": "is_day",
}

def _get_open_meteo_base_url() -> str:
    base_url = os.getenv("OPEN_METEO_FORECAST_BASE_URL")
    if not base_url:
        raise ValueError("OPEN_METEO_FORECAST_BASE_URL is not set")
    return base_url


def _get_open_meteo_timeout() -> float:
    timeout_value = os.getenv("OPEN_METEO_TIMEOUT_SECONDS")
    if not timeout_value:
        raise ValueError("OPEN_METEO_TIMEOUT_SECONDS is not set")
    try:
        return float(timeout_value)
    except ValueError as exc:
        raise ValueError("OPEN_METEO_TIMEOUT_SECONDS must be a number") from exc

class UpstreamError(Exception):
    def __init__(self, message: str, details: dict | None = None):
        super().__init__(message)
        self.details = details or {}


def _validate_and_normalize_hourly(hourly_data: object, hours: int) -> tuple[dict[str, list], int]:
    if not isinstance(hourly_data, dict):
        raise UpstreamError(
            "Open-Meteo response missing or invalid hourly block",
            details={
                "hourly_type": type(hourly_data).__name__,
                "requested_hours": hours,
            },
        )

    missing_keys = [key for key in _HOURLY_FIELD_MAP if key not in hourly_data]
    if missing_keys:
        raise UpstreamError(
            "Open-Meteo hourly block missing required fields",
            details={
                "missing_keys": missing_keys,
                "requested_hours": hours,
            },
        )

    non_list_keys = [
        key for key in _HOURLY_FIELD_MAP if not isinstance(hourly_data.get(key), list)
    ]
    if non_list_keys:
        raise UpstreamError(
            "Open-Meteo hourly block missing required fields",
            details={
                "non_list_keys": non_list_keys,
                "requested_hours": hours,
            },
        )

    normalized_hourly_columns = {
        normalized_key: hourly_data[upstream_key]
        for upstream_key, normalized_key in _HOURLY_FIELD_MAP.items()
    }
    field_lengths = {
        normalized_key: len(values)
        for normalized_key, values in normalized_hourly_columns.items()
    }
    lengths = set(field_lengths.values())
    if len(lengths) != 1:
        raise UpstreamError(
            "Open-Meteo hourly block has mismatched field lengths",
            details={
                "field_lengths": field_lengths,
                "requested_hours": hours,
            },
        )

    row_count = next(iter(lengths))
    if row_count == 0:
        raise UpstreamError(
            "Open-Meteo hourly block has no data",
            details={
                "field_lengths": field_lengths,
                "requested_hours": hours,
            },
        )

    point_count = min(hours, row_count)
    return normalized_hourly_columns, point_count


def _compute_hourly_start_index(
    current_time_raw: object,
    hourly_times_raw: list,
    hours: int,
) -> int:
    if not isinstance(current_time_raw, str):
        raise UpstreamError(
            "Open-Meteo response invalid",
            details={
                "current_time_type": type(current_time_raw).__name__,
                "requested_hours": hours,
            },
        )
    try:
        current_time = datetime.fromisoformat(current_time_raw)
    except ValueError as exc:
        raise UpstreamError(
            "Open-Meteo response invalid",
            details={
                "current_time": current_time_raw,
                "requested_hours": hours,
            },
        ) from exc

    for index, hourly_time_raw in enumerate(hourly_times_raw):
        if not isinstance(hourly_time_raw, str):
            raise UpstreamError(
                "Open-Meteo response invalid",
                details={
                    "hourly_time_index": index,
                    "hourly_time_type": type(hourly_time_raw).__name__,
                    "requested_hours": hours,
                },
            )
        try:
            hourly_time = datetime.fromisoformat(hourly_time_raw)
        except ValueError as exc:
            raise UpstreamError(
                "Open-Meteo response invalid",
                details={
                    "hourly_time_index": index,
                    "hourly_time": hourly_time_raw,
                    "requested_hours": hours,
                },
            ) from exc
        if hourly_time >= current_time:
            return index
    return 0

async def fetch_current_conditions(
    latitude: float,
    longitude: float,
    timezone: str = "auto",
    hours: int = 24,
) -> ForecastResponse:
    url = _get_open_meteo_base_url()
    timeout = httpx.Timeout(_get_open_meteo_timeout())
    params = {
        "latitude": latitude,
        "longitude": longitude,
        "timezone": timezone or "auto",
        "current": "temperature_2m,weather_code,wind_speed_10m,wind_direction_10m,relative_humidity_2m,is_day",
        "hourly": ",".join(
            [
                "temperature_2m",
                "weather_code",
                "precipitation_probability",
                "wind_speed_10m",
                "is_day",
            ]
        ),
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
        normalized_hourly_columns, point_count = _validate_and_normalize_hourly(
            data.get("hourly"),
            hours,
        )
        start_index = _compute_hourly_start_index(
            current.get("time"),
            normalized_hourly_columns["time"],
            hours,
        )
        row_count = len(normalized_hourly_columns["time"])
        end_index = min(start_index + point_count, row_count)

        hourly_points = []
        for i in range(start_index, end_index):
            try:
                hourly_points.append(
                    ForecastHourlyPoint(
                        time=normalized_hourly_columns["time"][i],
                        temperature=normalized_hourly_columns["temperature"][i],
                        weather_code=normalized_hourly_columns["weather_code"][i],
                        precipitation_probability=normalized_hourly_columns["precipitation_probability"][i],
                        wind_speed=normalized_hourly_columns["wind_speed"][i],
                        is_day=normalized_hourly_columns["is_day"][i],
                    )
                )
            except (ValidationError, TypeError, ValueError) as exc:
                row_summary = {
                    field_name: type(normalized_hourly_columns[field_name][i]).__name__
                    for field_name in normalized_hourly_columns
                }
                raise UpstreamError(
                    "Open-Meteo hourly block is invalid",
                    details={
                        "row_index": i,
                        "requested_hours": hours,
                        "row_summary": row_summary,
                    },
                ) from exc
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
                hourly=hourly_points,
            )
        except (TypeError, ValueError, ValidationError) as exc:
            raise UpstreamError("Open-Meteo response invalid") from exc

async def fetch_daily_forecast(
    latitude: float,
    longitude: float,
    timezone: str = "auto",
) -> DailyForecastResponse:
    url = _get_open_meteo_base_url()
    timeout = httpx.Timeout(_get_open_meteo_timeout())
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
    
