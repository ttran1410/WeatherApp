from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
from app.routes.geocoding import router as geocoding_router
from app.routes.open_meteo import router as open_meteo_router
import os

load_dotenv()

app = FastAPI(title="WeatherApp API")

cors_origins = os.getenv("CORS_ORIGINS")
allow_origins = (
    [origin.strip() for origin in cors_origins.split(",") if origin.strip()]
    if cors_origins
    else []
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=allow_origins,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


app.include_router(geocoding_router, prefix="/api")
app.include_router(open_meteo_router, prefix="/api")  # Includes /forecast and /daily-forecast


@app.get("/health")
async def health():
    return {"status": "ok"}
