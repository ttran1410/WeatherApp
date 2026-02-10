import pytest

from app.models.open_meteo import DailyForecastDay, DailyForecastResponse
from app.routes import open_meteo as open_meteo_route
from app.services.open_meteo import UpstreamError


@pytest.mark.asyncio
async def test_daily_forecast_missing_lat(async_client):
    res = await async_client.get("/api/daily-forecast?lon=-0.1")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_daily_forecast_missing_lon(async_client):
    res = await async_client.get("/api/daily-forecast?lat=51.5")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_daily_forecast_invalid_lat(async_client):
    res = await async_client.get("/api/daily-forecast?lat=abc&lon=-0.1")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_daily_forecast_success(monkeypatch, async_client):
    async def fake_fetch_daily(lat: float, lon: float, timezone: str):
        return DailyForecastResponse(
            daily=[
                DailyForecastDay(
                    date="2026-02-09",
                    temperature_min=10,
                    temperature_max=15,
                    weather_code=1,
                    humidity=80,
                    wind_speed=5,
                )
            ]
        )

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_daily_forecast", fake_fetch_daily)

    res = await async_client.get("/api/daily-forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 200
    data = res.json()
    assert "daily" in data
    assert data["daily"][0]["date"] == "2026-02-09"


@pytest.mark.asyncio
async def test_daily_forecast_upstream_failure(monkeypatch, async_client):
    async def fake_fetch_daily_fail(lat: float, lon: float, timezone: str):
        raise UpstreamError("fail")

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_daily_forecast", fake_fetch_daily_fail)

    res = await async_client.get("/api/daily-forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 502
    assert res.json()["detail"] == "upstream_unavailable"


@pytest.mark.asyncio
async def test_daily_forecast_unexpected_error_returns_500(monkeypatch, async_client):
    async def fake_fetch_daily_fail(lat: float, lon: float, timezone: str):
        raise RuntimeError("boom")

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_daily_forecast", fake_fetch_daily_fail)

    res = await async_client.get("/api/daily-forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 500
