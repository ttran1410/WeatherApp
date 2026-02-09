# WeatherApp Frontend

Flutter frontend for the WeatherApp.

## Download

```bash
git clone <YOUR_REPO_URL>
cd WeatherApp/frontend
```

## Requirements

- Flutter 3.10+
- Dart (bundled with Flutter)

## Install Flutter

Follow the official guide for your OS:

- https://docs.flutter.dev/get-started/install

Quick check:

```bash
flutter --version
flutter doctor
```

## Install & Setup

```bash
flutter pub get
cp .env.example .env
```

Edit .env if needed:

```
API_BASE_URL=http://127.0.0.1:8081
```

## Run (Debug)

```bash
flutter run -d web-server --web-port 8080
```

Open http://localhost:8080 in your browser.

## Run (Production-style)

```bash
flutter build web
```

Serve the build output with any static server.

## Tests

```bash
flutter test
```

## Quick UI Check

Start the backend, then search for a city like "Lon" in the app.

## Project Layout

- lib/ — App source (screens, services, models)
- test/ — Widget and unit tests
- web/ — Web entrypoint and assets
- .env.example — Environment template
