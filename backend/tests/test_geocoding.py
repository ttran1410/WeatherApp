import pytest

from app.models.geocoding import GeocodingResult
from app.routes import geocoding as geocoding_route
from app.services import geocoding as geocoding_service
from app.services.geocoding import UpstreamError


@pytest.mark.asyncio
async def test_geocoding_short_query(async_client):
    res = await async_client.get("/api/geocoding?q=a")
    assert res.status_code == 400


@pytest.mark.asyncio
async def test_geocoding_success(monkeypatch, async_client):
    async def fake_search(q: str, count: int):
        return [GeocodingResult(name="London", latitude=51.5072, longitude=-0.1276)]

    monkeypatch.setattr(geocoding_route, "search_geocoding", fake_search)

    res = await async_client.get("/api/geocoding?q=Lon")
    assert res.status_code == 200
    assert res.json()["results"][0]["name"] == "London"


@pytest.mark.asyncio
async def test_geocoding_upstream_error(monkeypatch, async_client):
    async def fake_search(q: str, count: int):
        raise UpstreamError("fail")

    monkeypatch.setattr(geocoding_route, "search_geocoding", fake_search)

    res = await async_client.get("/api/geocoding?q=Lon")
    assert res.status_code == 502


@pytest.mark.asyncio
async def test_geocoding_missing_query(async_client):
    res = await async_client.get("/api/geocoding")
    assert res.status_code == 400


def test_env_overrides_for_geocoding_base_url(monkeypatch):
    monkeypatch.setenv("GEOCODING_BASE_URL", "https://example.test/geo")
    assert geocoding_service._get_base_url() == "https://example.test/geo"


def test_env_overrides_for_geocoding_timeout(monkeypatch):
    monkeypatch.setenv("GEOCODING_TIMEOUT_SECONDS", "3.5")
    assert geocoding_service._get_timeout() == 3.5
