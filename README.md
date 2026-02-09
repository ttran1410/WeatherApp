# WeatherApp

Simple weather app with a FastAPI backend and Flutter frontend.

## Download

```bash
git clone <YOUR_REPO_URL>
cd WeatherApp
```

## Requirements

- Python 3.12+
- Flutter 3.10+
- Dart (comes with Flutter)

## Install & Setup

### Backend

```bash
cd backend
python -m venv ../.venv
source ../.venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Edit backend/.env if needed:

```
GEOCODING_BASE_URL=https://geocoding-api.open-meteo.com/v1/search
GEOCODING_TIMEOUT_SECONDS=5
CORS_ORIGINS=http://localhost:8080
```

### Frontend

```bash
cd frontend
flutter pub get
cp .env.example .env
```

Edit frontend/.env if needed:

```
API_BASE_URL=http://127.0.0.1:8081
```

## Run (Debug)

### Backend

```bash
cd backend
source ../.venv/bin/activate
python -m uvicorn app.main:app --host 127.0.0.1 --port 8081 --reload
```

### Frontend (Web)

```bash
cd frontend
flutter run -d web-server --web-port 8080
```

Open http://localhost:8080 in your browser.

## Run (Production-style)

### Backend

```bash
cd backend
source ../.venv/bin/activate
python -m uvicorn app.main:app --host 0.0.0.0 --port 8081
```

### Frontend (Web build)

```bash
cd frontend
flutter build web
```

Serve build output with any static server of your choice.

## Tests

### Backend

```bash
cd backend
source ../.venv/bin/activate
pytest
```

### Frontend

```bash
cd frontend
flutter test
```

## Quick API Check

```bash
curl "http://127.0.0.1:8081/api/geocoding?q=Lon"
```

## Project Structure

- backend/ — FastAPI service
- frontend/ — Flutter app
