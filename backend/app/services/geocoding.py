import os
from typing import List

import httpx

from app.models.geocoding import GeocodingResult
from app.services.open_meteo import UpstreamError


def _get_base_url() -> str:
    base_url = os.getenv("GEOCODING_BASE_URL")
    if not base_url:
        raise ValueError("GEOCODING_BASE_URL is not set")
    return base_url


def _get_timeout() -> float:
    timeout_value = os.getenv("GEOCODING_TIMEOUT_SECONDS")
    if not timeout_value:
        raise ValueError("GEOCODING_TIMEOUT_SECONDS is not set")
    try:
        return float(timeout_value)
    except ValueError as exc:
        raise ValueError("GEOCODING_TIMEOUT_SECONDS must be a number") from exc


async def search_geocoding(query: str, count: int = 10) -> List[GeocodingResult]:
    url = _get_base_url()
    timeout = httpx.Timeout(_get_timeout())
    async with httpx.AsyncClient(timeout=timeout) as client:
        response = await client.get(url, params={"name": query, "count": count})
        if response.status_code != 200:
            raise UpstreamError(f"Open-Meteo error: {response.status_code}")
        data = response.json()
        raw_results = data.get("results", []) or []
        return [
            GeocodingResult(
                id=item.get("id"),
                name=item.get("name"),
                country=item.get("country"),
                admin1=item.get("admin1"),
                latitude=item.get("latitude"),
                longitude=item.get("longitude"),
            )
            for item in raw_results
        ]
