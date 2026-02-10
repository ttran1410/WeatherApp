import pytest

from app.models.open_meteo import ForecastCurrent, ForecastHourlyPoint, ForecastResponse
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
async def test_forecast_invalid_hours(async_client):
    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1&hours=abc")
    assert res.status_code == 400
    assert res.json()["detail"] == "hours_invalid"


@pytest.mark.asyncio
async def test_forecast_success(monkeypatch, async_client):
    async def fake_fetch(lat: float, lon: float, timezone: str, hours: int):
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
            hourly=[
                ForecastHourlyPoint(
                    time="2026-02-09T12:00",
                    temperature=10.0,
                    weather_code=3,
                    precipitation_probability=20,
                    wind_speed=4.0,
                    is_day=1,
                ),
            ],
        )

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 200
    data = res.json()
    assert data["current"]["temperature"] == 10.5
    assert data["hourly"][0]["time"] == "2026-02-09T12:00"
    assert data["hourly"][0]["temperature"] == 10.0
    assert data["hourly"][0]["precipitation_probability"] == 20


@pytest.mark.asyncio
async def test_forecast_hours_clamped_to_48(monkeypatch, async_client):
    captured = {"hours": None}

    async def fake_fetch(lat: float, lon: float, timezone: str, hours: int):
        captured["hours"] = hours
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
            hourly=[],
        )

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1&hours=999")
    assert res.status_code == 200
    assert captured["hours"] == 48


@pytest.mark.asyncio
async def test_forecast_upstream_error(monkeypatch, async_client, caplog):
    async def fake_fetch(lat: float, lon: float, timezone: str, hours: int):
        raise UpstreamError(
            "Open-Meteo hourly block has mismatched field lengths",
            details={"field_lengths": {"time": 2, "temperature": 1}},
        )

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 502
    assert res.json()["detail"] == "upstream_unavailable"
    assert "forecast_upstream_error" in caplog.text
    record = next(
        record
        for record in caplog.records
        if record.message == "forecast_upstream_error"
    )
    assert record.lat == 51.5
    assert record.lon == -0.1
    assert record.timezone == "auto"
    assert record.hours == 24
    assert record.error == "Open-Meteo hourly block has mismatched field lengths"
    assert record.details["field_lengths"]["time"] == 2


@pytest.mark.asyncio
async def test_forecast_unexpected_error_returns_500(monkeypatch, async_client):
    async def fake_fetch(lat: float, lon: float, timezone: str, hours: int):
        raise RuntimeError("boom")

    monkeypatch.setattr(open_meteo_route.open_meteo, "fetch_current_conditions", fake_fetch)

    res = await async_client.get("/api/forecast?lat=51.5&lon=-0.1")
    assert res.status_code == 500
