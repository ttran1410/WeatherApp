# WeatherApp Backend

FastAPI backend for geocoding and weather support.

## Download

```bash
git clone <YOUR_REPO_URL>
cd WeatherApp/backend
```

## Requirements

- Python 3.12+

## Install & Setup

```bash
python -m venv ../.venv
source ../.venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Edit .env if needed:

```
GEOCODING_BASE_URL=https://geocoding-api.open-meteo.com/v1/search
GEOCODING_TIMEOUT_SECONDS=5
CORS_ORIGINS=http://localhost:8080
```

## Run (Debug)

```bash
source ../.venv/bin/activate
python -m uvicorn app.main:app --host 127.0.0.1 --port 8081 --reload
```

## Run (Production-style)

```bash
source ../.venv/bin/activate
python -m uvicorn app.main:app --host 0.0.0.0 --port 8081
```

## Tests

```bash
source ../.venv/bin/activate
pytest
```

## Quick API Check

```bash
curl "http://127.0.0.1:8081/api/geocoding?q=Lon"
```

## Project Layout

- app/ — FastAPI app code
- tests/ — Backend tests
- .env.example — Environment template
