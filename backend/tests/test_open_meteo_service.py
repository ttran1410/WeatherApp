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
async def test_open_meteo_current_conditions_parses_hourly_rows(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "latitude": 51.5,
                "longitude": -0.1,
                "timezone": "Europe/London",
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": ["2026-02-09T12:00", "2026-02-09T13:00"],
                    "temperature_2m": [10.0, 9.8],
                    "weather_code": [3, 2],
                    "precipitation_probability": [20, 10],
                    "wind_speed_10m": [4.0, 4.4],
                    "is_day": [1, 1],
                },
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

    result = await open_meteo.fetch_current_conditions(51.5, -0.1, hours=1)
    assert len(result.hourly) == 1
    assert result.hourly[0].temperature == 10.0
    assert result.hourly[0].precipitation_probability == 20


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_hourly_starts_from_next_slot(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "latitude": 51.5,
                "longitude": -0.1,
                "timezone": "Europe/London",
                "current": {
                    "time": "2026-02-09T10:30",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": [
                        "2026-02-09T09:00",
                        "2026-02-09T10:00",
                        "2026-02-09T11:00",
                        "2026-02-09T12:00",
                    ],
                    "temperature_2m": [8.9, 9.2, 9.8, 10.1],
                    "weather_code": [2, 3, 3, 1],
                    "precipitation_probability": [0, 10, 20, 15],
                    "wind_speed_10m": [3.0, 3.2, 3.8, 4.0],
                    "is_day": [1, 1, 1, 1],
                },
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

    result = await open_meteo.fetch_current_conditions(51.5, -0.1, hours=3)
    assert [point.time for point in result.hourly] == [
        "2026-02-09T11:00",
        "2026-02-09T12:00",
    ]


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_hourly_starts_from_exact_current_slot(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "latitude": 51.5,
                "longitude": -0.1,
                "timezone": "Europe/London",
                "current": {
                    "time": "2026-02-09T10:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": [
                        "2026-02-09T09:00",
                        "2026-02-09T10:00",
                        "2026-02-09T11:00",
                    ],
                    "temperature_2m": [8.9, 9.2, 9.8],
                    "weather_code": [2, 3, 3],
                    "precipitation_probability": [0, 10, 20],
                    "wind_speed_10m": [3.0, 3.2, 3.8],
                    "is_day": [1, 1, 1],
                },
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

    result = await open_meteo.fetch_current_conditions(51.5, -0.1, hours=2)
    assert [point.time for point in result.hourly] == [
        "2026-02-09T10:00",
        "2026-02-09T11:00",
    ]


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_hourly_near_end_returns_remaining_rows(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "latitude": 51.5,
                "longitude": -0.1,
                "timezone": "Europe/London",
                "current": {
                    "time": "2026-02-09T22:30",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": [
                        "2026-02-09T22:00",
                        "2026-02-09T23:00",
                    ],
                    "temperature_2m": [8.9, 9.2],
                    "weather_code": [2, 3],
                    "precipitation_probability": [0, 10],
                    "wind_speed_10m": [3.0, 3.2],
                    "is_day": [1, 1],
                },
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

    result = await open_meteo.fetch_current_conditions(51.5, -0.1, hours=24)
    assert [point.time for point in result.hourly] == ["2026-02-09T23:00"]


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_missing_hourly_block(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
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
        await open_meteo.fetch_current_conditions(51.5, -0.1)


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_missing_hourly_fields(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": ["2026-02-09T12:00"],
                    "temperature_2m": [10.0],
                    "weather_code": [3],
                    "wind_speed_10m": [4.0],
                    "is_day": [1],
                },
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

    with pytest.raises(UpstreamError) as exc:
        await open_meteo.fetch_current_conditions(51.5, -0.1)
    assert str(exc.value) == "Open-Meteo hourly block missing required fields"
    assert exc.value.details["missing_keys"] == ["precipitation_probability"]
    assert exc.value.details["requested_hours"] == 24


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_mismatched_hourly_lengths(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": ["2026-02-09T12:00"],
                    "temperature_2m": [10.0, 9.8],
                    "weather_code": [3],
                    "precipitation_probability": [20],
                    "wind_speed_10m": [4.0],
                    "is_day": [1],
                },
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

    with pytest.raises(UpstreamError) as exc:
        await open_meteo.fetch_current_conditions(51.5, -0.1)
    assert str(exc.value) == "Open-Meteo hourly block has mismatched field lengths"
    assert exc.value.details["requested_hours"] == 24


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_empty_hourly_lists(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": [],
                    "temperature_2m": [],
                    "weather_code": [],
                    "precipitation_probability": [],
                    "wind_speed_10m": [],
                    "is_day": [],
                },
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

    with pytest.raises(UpstreamError) as exc:
        await open_meteo.fetch_current_conditions(51.5, -0.1)
    assert str(exc.value) == "Open-Meteo hourly block has no data"
    assert exc.value.details["requested_hours"] == 24
    assert exc.value.details["field_lengths"]["time"] == 0


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_non_list_hourly_field(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": ["2026-02-09T12:00"],
                    "temperature_2m": [10.0],
                    "weather_code": [3],
                    "precipitation_probability": 20,
                    "wind_speed_10m": [4.0],
                    "is_day": [1],
                },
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

    with pytest.raises(UpstreamError) as exc:
        await open_meteo.fetch_current_conditions(51.5, -0.1)
    assert str(exc.value) == "Open-Meteo hourly block missing required fields"
    assert exc.value.details["non_list_keys"] == ["precipitation_probability"]
    assert exc.value.details["requested_hours"] == 24


@pytest.mark.asyncio
async def test_open_meteo_current_conditions_invalid_hourly_row_value(monkeypatch):
    class FakeResponse:
        status_code = 200

        def json(self):
            return {
                "current": {
                    "time": "2026-02-09T12:00",
                    "temperature_2m": 10.5,
                    "weather_code": 3,
                    "wind_speed_10m": 4.2,
                    "wind_direction_10m": 180,
                    "relative_humidity_2m": 60,
                    "is_day": 1,
                },
                "hourly": {
                    "time": ["2026-02-09T12:00"],
                    "temperature_2m": ["bad-temperature"],
                    "weather_code": [3],
                    "precipitation_probability": [20],
                    "wind_speed_10m": [4.0],
                    "is_day": [1],
                },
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

    with pytest.raises(UpstreamError) as exc:
        await open_meteo.fetch_current_conditions(51.5, -0.1)
    assert str(exc.value) == "Open-Meteo hourly block is invalid"
    assert exc.value.details["row_index"] == 0
    assert exc.value.details["requested_hours"] == 24
    assert exc.value.details["row_summary"]["temperature"] == "str"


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
