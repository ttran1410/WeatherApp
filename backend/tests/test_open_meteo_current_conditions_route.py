import pytest

from app.models.open_meteo import ForecastCurrent, ForecastResponse
from app.routes import open_meteo as open_meteo_route
from app.services.open_meteo import UpstreamError


@pytest.mark.asyncio
async def test_forecast_missing_lat(async_client):
    res = await async_client.get("/api/forecast?lon=-0.1")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_forecast_missing_lon(async_client):
    res = await async_client.get("/api/forecast?lat=51.5")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_forecast_invalid_lat(async_client):
    res = await async_client.get("/api/forecast?lat=abc&lon=-0.1")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_forecast_success(monkeypatch, async_client):
    async def fake_fetch(lat: float, lon: float, timezone: str):
        return ForecastResponse(
            latitude=lat,
            longitude=lon,
            timezone=timezone,
            current=ForecastCurrent(
                time="2026-02-09T12:00",
                temperature=10.5,
                weather_code=3,
                wind_speed=4.2,
                wind_direction=180,
                humidity=60,
                is_day=1,
            ),
        )

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 200
    data = res.json()
    assert data["current"]["temperature"] == 10.5


@pytest.mark.asyncio
async def test_forecast_upstream_error(monkeypatch, async_client):
    async def fake_fetch(lat: float, lon: float, timezone: str):
        raise UpstreamError("fail")

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 502
    assert res.json()["detail"] == "upstream_unavailable"


@pytest.mark.asyncio
async def test_forecast_unexpected_error_returns_500(monkeypatch, async_client):
    async def fake_fetch(lat: float, lon: float, timezone: str):
        raise RuntimeError("boom")

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 500
