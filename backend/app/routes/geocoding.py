from fastapi import APIRouter, HTTPException, Query
from app.models.geocoding import GeocodingResponse
from app.services.open_meteo import search_geocoding, UpstreamError

router = APIRouter()


@router.get("/geocoding", response_model=GeocodingResponse)
async def geocoding(q: str = Query(...), count: int = 10):
    query = (q or "").strip()
    if len(query) < 2:
        raise HTTPException(status_code=400, detail="query_too_short")
    try:
        results = await search_geocoding(query, count)
        return GeocodingResponse(results=results)
    except UpstreamError:
        raise HTTPException(status_code=502, detail="upstream_unavailable")
