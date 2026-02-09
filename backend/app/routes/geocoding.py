import logging

from fastapi import APIRouter, HTTPException, Query
from app.models.geocoding import GeocodingResponse
from app.services.open_meteo import search_geocoding, UpstreamError

router = APIRouter()
logger = logging.getLogger(__name__)


@router.get("/geocoding", response_model=GeocodingResponse)
async def geocoding(q: str | None = Query(None), count: int = Query(10, ge=1, le=20)):
    query = (q or "").strip()
    if len(query) < 2:
        raise HTTPException(status_code=400, detail="query_too_short")
    try:
        safe_count = min(max(count, 1), 20)
        results = await search_geocoding(query, safe_count)
        return GeocodingResponse(results=results)
    except UpstreamError as exc:
        logger.warning("geocoding_upstream_error", extra={"query": query, "error": str(exc)})
        raise HTTPException(status_code=502, detail="upstream_unavailable")
