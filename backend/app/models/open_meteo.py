from pydantic import BaseModel


class ForecastCurrent(BaseModel):
    time: str
    temperature: float
    weather_code: int
    wind_speed: float
    wind_direction: float
    humidity: float | None = None
    is_day: int | None = None


class ForecastHourlyPoint(BaseModel):
    time: str
    temperature: float
    weather_code: int
    precipitation_probability: float
    wind_speed: float
    is_day: int


class DailyForecastDay(BaseModel):
    date: str
    temperature_min: float
    temperature_max: float
    weather_code: int
    humidity: float
    wind_speed: float

class DailyForecastResponse(BaseModel):
    daily: list[DailyForecastDay]

class ForecastResponse(BaseModel):
    latitude: float
    longitude: float
    timezone: str
    current: ForecastCurrent
    hourly: list[ForecastHourlyPoint]
