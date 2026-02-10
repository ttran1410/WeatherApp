import pytest

from app.services import open_meteo
from app.services.open_meteo import UpstreamError


def test_env_overrides_for_open_meteo_base_url(monkeypatch):
    monkeypatch.setenv("OPEN_METEO_FORECAST_BASE_URL", "https://example.test/forecast")
    assert open_meteo._get_open_meteo_base_url() == "https://example.test/forecast"


def test_env_overrides_for_open_meteo_timeout(monkeypatch):
    monkeypatch.setenv("OPEN_METEO_TIMEOUT_SECONDS", "4.2")
    assert open_meteo._get_open_meteo_timeout() == 4.2


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_invalid_json_response(monkeypatch):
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

    monkeypatch.setenv("OPEN_METEO_FORECAST_BASE_URL", "https://example.test/forecast")
    monkeypatch.setenv("OPEN_METEO_TIMEOUT_SECONDS", "3")
    monkeypatch.setattr(open_meteo.httpx, "AsyncClient", lambda timeout: FakeClient())

    with pytest.raises(UpstreamError):
        await open_meteo.fetch_current_conditions(51.5, -0.1)


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_non_200_response(monkeypatch):
    class FakeResponse:
        status_code = 503

        def json(self):
            return {}

    class FakeClient:
        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, tb):
            return False

        async def get(self, url, params=None):
            return FakeResponse()

    monkeypatch.setenv("OPEN_METEO_FORECAST_BASE_URL", "https://example.test/forecast")
    monkeypatch.setenv("OPEN_METEO_TIMEOUT_SECONDS", "3")
    monkeypatch.setattr(open_meteo.httpx, "AsyncClient", lambda timeout: FakeClient())

    with pytest.raises(UpstreamError):
        await open_meteo.fetch_current_conditions(51.5, -0.1)


@pytest.mark.asyncio
async def test_open_meteo_daily_forecast_invalid_json_response(monkeypatch):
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

    monkeypatch.setenv("OPEN_METEO_FORECAST_BASE_URL", "https://example.test/forecast")
    monkeypatch.setenv("OPEN_METEO_TIMEOUT_SECONDS", "3")
    monkeypatch.setattr(open_meteo.httpx, "AsyncClient", lambda timeout: FakeClient())

    with pytest.raises(UpstreamError):
        await open_meteo.fetch_daily_forecast(51.5, -0.1)


@pytest.mark.asyncio
async def test_open_meteo_daily_forecast_non_200_response(monkeypatch):
    class FakeResponse:
        status_code = 503

        def json(self):
            return {}

    class FakeClient:
        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, tb):
            return False

        async def get(self, url, params=None):
            return FakeResponse()

    monkeypatch.setenv("OPEN_METEO_FORECAST_BASE_URL", "https://example.test/forecast")
    monkeypatch.setenv("OPEN_METEO_TIMEOUT_SECONDS", "3")
    monkeypatch.setattr(open_meteo.httpx, "AsyncClient", lambda timeout: FakeClient())

    with pytest.raises(UpstreamError):
        await open_meteo.fetch_daily_forecast(51.5, -0.1)


@pytest.mark.asyncio
async def test_open_meteo_daily_forecast_missing_required_fields(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "daily": {
                    "time": ["2026-02-09"],
                    "temperature_2m_min": [10],
                    "temperature_2m_max": [15],
                    "weather_code": [1],
                    # Missing humidity and wind speed fields
                }
            }

    class FakeClient:
        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, tb):
            return False

        async def get(self, url, params=None):
            return FakeResponse()

    monkeypatch.setenv("OPEN_METEO_FORECAST_BASE_URL", "https://example.test/forecast")
    monkeypatch.setenv("OPEN_METEO_TIMEOUT_SECONDS", "3")
    monkeypatch.setattr(open_meteo.httpx, "AsyncClient", lambda timeout: FakeClient())

    with pytest.raises(UpstreamError):
        await open_meteo.fetch_daily_forecast(51.5, -0.1)
