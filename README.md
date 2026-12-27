# Weather Pro 🌍

Worldwide weather app built with Flutter + Dart, powered by the free
[Open-Meteo](https://open-meteo.com) APIs (no API key needed).

Package: `com.shourov.meteoworld`

## Features

- **Weather forecast** — current conditions, hourly (next 24 h chart + strip),
  daily forecast up to **16 days** with temperature range bars
- **Air quality** — US AQI + European AQI with colour gauge, PM2.5, PM10,
  NO₂, SO₂, CO, O₃, dust, UV index
- **Flood** — GloFAS river discharge, today + 30-day chart
- **Marine** — wave height/direction/period, wind wave, swell, sea surface
  temperature, ocean current (section auto-hides inland)
- **Details** — wind + gusts + direction, humidity, dew point, pressure,
  cloud cover, visibility, precipitation, UV, solar radiation
  (shortwave/direct/diffuse), soil temperature & moisture, elevation
- **Sun** — sunrise, sunset, daylight & sunshine duration
- **Location** — GPS button (geolocator) **and** manual worldwide city
  search (Open-Meteo geocoding, debounced). Last location is remembered.
- **Fast reload** — all 5 APIs fetched in parallel (`Future.wait`),
  pull-to-refresh + refresh button, last data cached
  (shared_preferences) and shown instantly on reopen, loading skeleton.

## Open-Meteo endpoints used

| Data | Endpoint |
|---|---|
| Forecast (current/hourly/daily) | `api.open-meteo.com/v1/forecast` |
| Air quality | `air-quality-api.open-meteo.com/v1/air-quality` |
| Flood | `flood-api.open-meteo.com/v1/flood` |
| Marine | `marine-api.open-meteo.com/v1/marine` |
| Elevation | `api.open-meteo.com/v1/elevation` |
| City search | `geocoding-api.open-meteo.com/v1/search` |

Note: Open-Meteo data is model/reanalysis data, not ground-station
measurements.

## Build

### GitHub Actions (recommended)

Push to `main` (or run the workflow manually). The workflow in
`.github/workflows/build.yml`:

1. Sets up Java 17 + Flutter 3.24.5 + Gradle 8.10.2
2. Builds **release APK** and **release AAB**
3. Uploads both as the `meteoworld-release` workflow artifact
4. Publishes **only the APK** to the GitHub Release `v1.0.0`
   (the AAB stays private in the artifact)

Release builds are signed with the debug key
(`signingConfig = signingConfigs.debug` in `android/app/build.gradle`),
so the APK installs directly without any keystore secret. For a Play
Store upload, replace it with a real upload keystore.

### Local

```bash
flutter pub get
flutter run                     # debug on device/emulator
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release
```

## Project structure

```
lib/
  main.dart          app entry + theme
  home_screen.dart   all sections, GPS, cache, pull-to-refresh
  search_screen.dart worldwide city search
  api_service.dart   Open-Meteo calls (parallel)
  models.dart        Place / MeteoData models
  widgets.dart       cards, tiles, line chart, AQI gauge, skeleton
android/             Android project (location + internet permissions)
.github/workflows/   build.yml (APK + AAB)
```
