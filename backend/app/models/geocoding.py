from pydantic import BaseModel
from typing import List, Optional


class GeocodingResult(BaseModel):
    id: Optional[int] = None
    name: str
    country: Optional[str] = None
    admin1: Optional[str] = None
    latitude: float
    longitude: float


class GeocodingResponse(BaseModel):
    results: List[GeocodingResult]
