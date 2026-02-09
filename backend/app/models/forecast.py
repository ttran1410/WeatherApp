from pydantic import BaseModel


class ForecastCurrent(BaseModel):
    time: str
    temperature: float
    weather_code: int
    wind_speed: float
    wind_direction: float
    humidity: float | None = None
    is_day: int | None = None


class ForecastResponse(BaseModel):
    latitude: float
    longitude: float
    timezone: str
    current: ForecastCurrent