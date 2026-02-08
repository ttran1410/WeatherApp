# Weather App — Group Design Document

**Team Members:** Tuan Tran, Nguỵet Le, Tram Do, Ngan Luu  
**Date:** 2026-02-08  
**Version:** 1.0

---

## 1. Project Overview
We are building a multi‑platform weather application with a Flutter frontend and a Python backend. The app delivers current, hourly, and daily forecasts with saved places, localization, and optional enhancements like notifications and widgets. It targets users who need reliable, fast weather insights across web and mobile.

## 2. Goals & Objectives
* **Core Goal:** Deliver a web MVP that supports end‑to‑end daily weather use: current, hourly, and daily forecasts; detailed metrics; city search with autocomplete; saved places; preferences (units/time); localization; and offline access to last cached data.
* **Secondary Goal:** Extend the MVP to mobile parity and add enhancements (map, notifications, widgets, polish).

## 3. The User Journey
* **The Experience:** Users open the app, view current conditions, explore hourly/daily forecasts, search for a city, save favorite places, and set preferences (units/time/language). If offline, they still see the last cached forecast.
* **Inputs:** Search queries, place selection, settings toggles, optional location permissions (mobile), and notification preferences (Phase 3).

## 4. Program Logic (Step-by-Step)
1. **Initialization:**
  - Load app settings (theme, units, time format, language) from Isar.
  - Load last cached forecast and saved places.
  - Initialize `WeatherController`, localization, and connectivity listeners.
2. **Location Resolution:**
  - If a saved place is selected, use its coordinates.
  - If on mobile and permission granted, resolve current GPS location.
  - If no location selected, prompt search input.
3. **Data Request:**
  - Build request parameters (lat/lon, units, time format, language).
  - Call Python backend forecast endpoint.
4. **Backend Processing:**
  - Check cache for valid TTL; return cached result when available.
  - If cache miss, fetch from Open‑Meteo and normalize response.
  - Store normalized response in backend cache.
5. **Client Processing:**
  - Parse response into models (current, hourly, daily, metrics).
  - Persist forecast to Isar cache with timestamp.
6. **UI Rendering:**
  - Render current, hourly, daily, and metrics sections.
  - Update saved places list and last update time.
7. **Offline Handling:**
  - If network unavailable, read from Isar cache.
  - Show offline banner and last updated timestamp.
8. **Refresh Loop:**
  - Trigger refresh based on TTL, pull‑to‑refresh, or app resume.
  - Update UI and cache after each successful refresh.

## 5. Team Responsibility Breakdown
Each member owns both coding and testing responsibilities in their focus area.

### Coding Responsibilities
- Backend API design and caching strategy implementation.
- Flutter UI screens (Home/Places/Settings/Onboarding/Map) and state management.
- Data layer integration (Dio client, models, local cache with Isar).
- Localization setup and content integration.
- Feature implementation for search, saved places, preferences, and offline mode.

### Testing Responsibilities
- Define test cases and acceptance criteria for assigned features.
- Execute functional tests (web and mobile), report defects, verify fixes.
- Validate edge cases (offline, empty states, permissions, localization).
- Participate in milestone regression testing and sign‑off checks.

## 6. High‑Level Architecture Design
- **Client:** Flutter app (Web/iOS/Android/Desktop)
- **Backend:** Python FastAPI (proxy + cache + normalization)
- **External Services:** Open‑Meteo Forecast + Geocoding APIs
- **Storage:** Isar (client), Redis/in‑memory cache (backend)

## 7. Project Structure (Proposed)
- **frontend/**
  - **lib/**
    - **main.dart**
    - **controllers/**
    - **services/**
    - **data/models/**
    - **data/local/**
    - **screens/**
    - **widgets/**
  - **assets/**
- **backend/**
  - **app/main.py**
  - **app/routes/**
  - **app/services/**
  - **app/models/**
  - **app/config/**
  - **tests/**

## 8. Module & Component Breakdown
* **Flutter App**
  - `main.dart`: App entry, theme/localization setup
  - `controllers/weather_controller.dart`: GetX state handling
  - `services/api_client.dart`: Dio client to backend
  - `data/models/*`: Freezed/JSON models
  - `data/local/*`: Isar repositories for cache and settings
  - `screens/*`: Home, Places, Settings, Onboarding, Map (Phase 3)
  - `widgets/*`: Shared UI components

* **Python Backend**
  - `app/main.py`: FastAPI entry
  - `app/routes/weather.py`: Forecast endpoints
  - `app/routes/geocoding.py`: Search endpoints
  - `app/services/cache.py`: Cache strategy (in‑memory/Redis)
  - `app/services/open_meteo.py`: Upstream API client
  - `app/models/*`: Response schemas

* **Testing & QA**
  - Test plan for Phase 1–3 features
  - Regression checklist per milestone

## 9. Data Storage & Structures
* **Client Storage:** Isar for settings, saved places, and weather cache.
* **Backend Cache:** In‑memory or Redis with TTL.
* **Models:** Typed models for current, hourly, daily, metrics, and geocoding results.

## 10. User Stories & Tasks
### Phase 1 — Must Have
- **RA-US-001:** As a user, I want to search for cities with autocomplete so I can quickly find locations.
  - **Assignee:** Tuan Tran
  - RA-US-001-T1: Implement search UI with autocomplete.
  - RA-US-001-T2: Integrate geocoding via backend and show suggestions.
- **RA-US-002:** As a user, I want to see current conditions for a selected location so I can decide what to wear.
  - **Assignee:** Tuan Tran
  - RA-US-002-T1: Implement current conditions UI and data binding.
  - RA-US-002-T2: Implement forecast fetch for current location (via backend).
- **RA-US-003:** As a user, I want to view an hourly forecast so I can plan my next few hours.
  - **Assignee:** Tuan Tran
  - RA-US-003-T1: Implement hourly forecast UI timeline.
  - RA-US-003-T2: Implement hourly forecast data parsing and display.
- **RA-US-004:** As a user, I want to view a daily forecast so I can plan the week.
  - **Assignee:** Tuan Tran
  - RA-US-004-T1: Implement daily forecast cards and details view.
  - RA-US-004-T2: Implement daily forecast data parsing and display.
- **RA-US-005:** As a user, I want to see detailed metrics (humidity, wind, pressure, visibility, UV) so I can make informed decisions.
  - **Assignee:** Tuan Tran
  - RA-US-005-T1: Implement metrics UI section.
  - RA-US-005-T2: Map and format metric values from API response.
- **RA-US-006:** As a user, I want to save places and reorder them so I can access my favorites quickly.
  - **Assignee:** Tuan Tran
  - RA-US-006-T1: Implement saved places list UI with reorder.
  - RA-US-006-T2: Implement saved places add/edit/delete and persistence.
- **RA-US-007:** As a user, I want to change units and time format so the app matches my preferences.
  - **Assignee:** Ngan Luu
  - RA-US-007-T1: Implement units and time format preferences UI.
  - RA-US-007-T2: Persist preferences and apply to all views.
- **RA-US-008:** As a user, I want to use the app in my language so it is easy to read.
  - **Assignee:** Tram Do
  - RA-US-008-T1: Implement localization infrastructure and language switcher.
  - RA-US-008-T2: Provide at least 1–2 language packs.
- **RA-US-009:** As a user, I want the app to show the last cached forecast when offline so I still have access to weather data.
  - **Assignee:** Nguỵet Le
  - RA-US-009-T1: Implement offline cache read/write for last forecast.
  - RA-US-009-T2: Show cached data with offline state messaging.

### Phase 2 — Should Have
- **RA-US-010:** As a user, I want to use my current location on mobile so I can see local weather quickly.
  - **Assignee:** Nguỵet Le
  - RA-US-010-T1: Implement mobile geolocation permission flow.
  - RA-US-010-T2: Implement current location selection and fallback.
- **RA-US-011:** As a user, I want the app to refresh data intelligently so I get up‑to‑date forecasts without excessive loading.
  - **Assignee:** Ngan Luu
  - RA-US-011-T1: Implement cache invalidation rules.
  - RA-US-011-T2: Implement background refresh strategy (client + backend).
- **RA-US-012:** As a first‑time user, I want basic onboarding so I understand the app quickly.
  - **Assignee:** Tram Do
  - RA-US-012-T1: Implement basic onboarding screens and skip/finish flow.
  - RA-US-012-T2: Persist onboarding completion state.
- **RA-US-013:** As a user, I want to switch themes so the app fits my preference or device settings.
  - **Assignee:** Nguỵet Le
  - RA-US-013-T1: Implement theme selection (system/light/dark).
  - RA-US-013-T2: Persist theme preference and apply globally.

### Phase 3 — Nice to Have
- **RA-US-014:** As a user, I want to explore weather on a map so I can see nearby conditions.
  - **Assignee:** Tuan Tran
  - RA-US-014-T1: Implement map view with optional toggle.
  - RA-US-014-T2: Add map cache and basic interaction controls.
- **RA-US-015:** As a user, I want optional notifications so I can receive timely updates.
  - **Assignee:** Tuan Tran
  - RA-US-015-T1: Implement notification scheduling and user time windows.
  - RA-US-015-T2: Add notification preference toggles in settings.
- **RA-US-016:** As a user, I want a home‑screen widget on Android so I can check weather quickly.
  - **Assignee:** Tuan Tran
  - RA-US-016-T1: Implement Android widget updates via background tasks.
  - RA-US-016-T2: Add widget configuration for location and units.
- **RA-US-017:** As a user, I want a smoother, faster UI so the app feels polished.
  - **Assignee:** Ngan Luu
  - RA-US-017-T1: Perform UI polish and accessibility checks.
  - RA-US-017-T2: Optimize performance (rendering, caching, API calls).

## 11. Development Timeline (Milestones)
1. **Milestone 1 — Phase 1 (Must Have) Complete:** Deliver RA-US-001 through RA-US-009.
2. **Milestone 2 — Phase 2 (Should Have) Complete:** Deliver RA-US-010 through RA-US-013.
3. **Milestone 3 — Phase 3 (Nice to Have) Complete:** Deliver RA-US-014 through RA-US-017.

---

### Team Checklist
* **Consistency:** Shared naming conventions and folder structure for Flutter + Python modules.
* **Communication:** Weekly sync + daily async updates (Teams or WhatsApp).
* **Integration:** Validate client‑backend contract and cache behavior per milestone.
