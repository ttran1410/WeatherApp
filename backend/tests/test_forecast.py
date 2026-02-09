import pytest
from httpx import ASGITransport, AsyncClient

from app.main import app
from app.models.forecast import ForecastCurrent, ForecastResponse, DailyForecastDay, DailyForecastResponse
@pytest.mark.asyncio
async def test_daily_forecast_missing_lat():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/daily-forecast?lon=-0.1")
        assert res.status_code == 400

@pytest.mark.asyncio
async def test_daily_forecast_missing_lon():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/daily-forecast?lat=51.5")
        assert res.status_code == 400

@pytest.mark.asyncio
async def test_daily_forecast_invalid_lat():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/daily-forecast?lat=abc&lon=-0.1")
        assert res.status_code == 400

@pytest.mark.asyncio
async def test_daily_forecast_success(monkeypatch):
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
    monkeypatch.setattr(open_meteo, "fetch_daily_forecast", fake_fetch_daily)
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/daily-forecast?lat=51.5&lon=-0.1")
        assert res.status_code == 200
        data = res.json()
        assert "daily" in data
        assert data["daily"][0]["date"] == "2026-02-09"

@pytest.mark.asyncio
async def test_daily_forecast_upstream_failure(monkeypatch):
    async def fake_fetch_daily_fail(lat: float, lon: float, timezone: str):
        raise UpstreamError("fail")
    monkeypatch.setattr(open_meteo, "fetch_daily_forecast", fake_fetch_daily_fail)
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/daily-forecast?lat=51.5&lon=-0.1")
        assert res.status_code == 502
        assert res.json()["detail"] == "upstream_unavailable"
from app.routes import forecast as forecast_route
from app.services import open_meteo
from app.services.open_meteo import UpstreamError


@pytest.mark.asyncio
async def test_forecast_missing_lat():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/forecast?lon=-0.1")
        assert res.status_code == 400


@pytest.mark.asyncio
async def test_forecast_missing_lon():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/forecast?lat=51.5")
        assert res.status_code == 400


@pytest.mark.asyncio
async def test_forecast_invalid_lat():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/forecast?lat=abc&lon=-0.1")
        assert res.status_code == 400


@pytest.mark.asyncio
async def test_forecast_success(monkeypatch):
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

    monkeypatch.setattr(open_meteo, "fetch_current_conditions", fake_fetch)

    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/forecast?lat=51.5&lon=-0.1")
        assert res.status_code == 200
        data = res.json()
        assert data["current"]["temperature"] == 10.5


@pytest.mark.asyncio
async def test_forecast_upstream_error(monkeypatch):
    async def fake_fetch(lat: float, lon: float, timezone: str):
        raise UpstreamError("fail")

    monkeypatch.setattr(open_meteo, "fetch_current_conditions", fake_fetch)

    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        res = await ac.get("/api/forecast?lat=51.5&lon=-0.1")
        assert res.status_code == 502


def test_env_overrides_for_forecast_base_url(monkeypatch):
    monkeypatch.setenv("FORECAST_BASE_URL", "https://example.test/forecast")
    assert open_meteo._get_forecast_base_url() == "https://example.test/forecast"


def test_env_overrides_for_forecast_timeout(monkeypatch):
    monkeypatch.setenv("FORECAST_TIMEOUT_SECONDS", "4.2")
    assert open_meteo._get_forecast_timeout() == 4.2


@pytest.mark.asyncio
async def test_forecast_invalid_json_response(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            raise ValueError("invalid json")

    class FakeClient:
        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, tb):
            return False

        async def get(self, url, params=None):
            return FakeResponse()

    monkeypatch.setenv("FORECAST_BASE_URL", "https://example.test/forecast")
    monkeypatch.setenv("FORECAST_TIMEOUT_SECONDS", "3")
    monkeypatch.setattr(open_meteo.httpx, "AsyncClient", lambda timeout: FakeClient())

    with pytest.raises(UpstreamError):
        await open_meteo.fetch_current_conditions(51.5, -0.1)