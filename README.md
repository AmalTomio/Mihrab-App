<h1 align="center">
  <img src="docs/assets/mihrab-logo.png" alt="Mihrab logo" width="64" valign="middle" /> Mihrab <sub>محراب</sub>
</h1>

<p align="center">
  <a href="https://github.com/AmalTomio/Mihrab-App/actions/workflows/backend-ci.yml"><img src="https://github.com/AmalTomio/Mihrab-App/actions/workflows/backend-ci.yml/badge.svg?branch=main" alt="Backend CI status on main" /></a>
  <a href="https://github.com/AmalTomio/Mihrab-App/actions/workflows/mobile-ci.yml"><img src="https://github.com/AmalTomio/Mihrab-App/actions/workflows/mobile-ci.yml/badge.svg?branch=main" alt="Flutter iOS CI status on main" /></a>
  <img src="https://img.shields.io/badge/platform-iOS-4493F8?style=flat" alt="Platform: iOS" />
  <img src="https://img.shields.io/badge/accounts-none-2E8B57?style=flat" alt="No account required" />
</p>

<h2 align="center">Closer to every prayer.</h2>

<p align="center">
  A free, account-free iOS prayer app for Malaysia and Singapore. Official prayer times that work offline, a Qibla compass, reminders, nearby mosques and a private worship tracker, with nothing to sign up for.
</p>

<p align="center">
  <a href="#features"><b>Features</b></a> &nbsp;·&nbsp;
  <a href="#data-sources"><b>Data sources</b></a> &nbsp;·&nbsp;
  <a href="#privacy"><b>Privacy</b></a> &nbsp;·&nbsp;
  <a href="#getting-started"><b>Getting started</b></a> &nbsp;·&nbsp;
  <a href="#tests-and-ci"><b>Tests</b></a> &nbsp;·&nbsp;
  <a href="#current-limitations"><b>Limitations</b></a>
</p>

> **Status:** a personal learning and portfolio project, built to practise Flutter, Dart, Python, FastAPI and native iOS development. There is no public release and no App Store build. You run it yourself from this repository.

## What it is

Mihrab is for Muslims in Malaysia and Singapore who want a quiet, uncluttered prayer app at home or on the move. It opens on today's prayer times, counts down to the next prayer and keeps working without a connection. There is no sign-up, no advertising and no analytics, and Mihrab never sends your prayer journal anywhere.

It has three tabs: **Prayer**, **Nearby** and **Tracker**. Settings sit in the toolbar.

## Features

<table>
<tr>
<td width="50%" valign="top">

### Official prayer times

Today's five prayers with a live countdown to the next one. Imsak, sunrise, Dhuha and the last third of the night sit in a collapsed section. Browse any day or the monthly calendar.

The app downloads the whole year for your zone and stores it on the device, so the times still show with no signal. If a refresh fails, the saved times stay.

</td>
<td width="50%" valign="top">

### Hijri dates

The header and the calendar show the Hijri date. Malaysian days use the official Hijri date from the JAKIM timetable. Where no official date exists, the app shows a calculated one and marks it as calculated.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Qibla compass

A small compass on the Prayer tab and a full-screen one. The bearing is calculated on the device from your coordinates, so it works anywhere in the world and needs no network. The heading comes from a native iOS bridge. The compass says when it needs calibrating and does not draw a needle it cannot trust.

</td>
<td width="50%" valign="top">

### Reminders

Choose which prayers to be reminded of, at prayer time or a set number of minutes before. Add a Friday reminder and Sahur and Iftar reminders for Ramadan. Reminders are scheduled locally for the next seven days from your saved timetable. The app asks for notification permission only after you choose to set up reminders.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Live Activities

In the final hour before a prayer, the Lock Screen and the Dynamic Island show a native countdown. Needs iOS 16.2 or later and can be switched off in Settings. It starts while the app is open. Mihrab does not claim to start it in the background.

</td>
<td width="50%" valign="top">

### Nearby mosques and surau

Lists the mosques and surau within 3 km of you from OpenStreetMap, and widens the search to 5 km, 10 km, then 25 km, when there are none. Results are sorted by straight-line distance and carry the OpenStreetMap attribution. Open any place in Apple Maps, Google Maps or Waze.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Private tracker

Record daily prayers, keep a separate Qada ledger and log Ramadan fasting. Everything is stored in a local database on the device. A day with no record is never treated as a missed prayer.

</td>
<td width="50%" valign="top">

### English and Malay

English by default, Bahasa Melayu as an option. Arabic script is used for religious labels. Time format, light and dark appearance, text size and haptics follow your device or can be set in Settings.

</td>
</tr>
</table>

## Data sources

| Data | Source | Official or calculated |
| --- | --- | --- |
| Malaysian prayer times | [JAKIM](https://www.e-solat.gov.my/) timetables, fetched through the [Waktu Solat](https://api.waktusolat.app/) API | Official |
| Malaysian prayer zones and automatic zone lookup | Waktu Solat | Provider data |
| Singapore prayer times | [MUIS](https://data.gov.sg/collections/2312/view) timetable on data.gov.sg | Official |
| Malaysian Hijri dates | JAKIM, in the same timetable | Official |
| Other Hijri dates (including Singapore) | [AlAdhan](https://aladhan.com/) calendar, Umm al-Qura method | Calculated, for display only |
| Qibla bearing | Calculated on the device from your coordinates | Calculated |
| Last third of the night | Calculated from Maghrib to the next Fajr | Calculated |
| Mosques and surau | [OpenStreetMap](https://www.openstreetmap.org/copyright) through the Overpass API | Community data, may be incomplete |

Mihrab never changes an official prayer time and never fills a missing day with an estimate. If the official timetable is missing, the app says so. Calculated Hijri dates are for display only: reminders and the fasting tracker read the official dates and nothing else.

Nearby results are © OpenStreetMap contributors, available under the [Open Database Licence](https://www.openstreetmap.org/copyright).

## Privacy

**Stays on your device**

- The worship journal: daily prayers, Qada and fasting. Mihrab never sends it anywhere.
- Your settings, chosen zone and downloaded timetables.
- The Qibla bearing, which is calculated locally.
- There are no accounts, no analytics and no background location tracking. The app asks for location only while you are using it.

**Sent to other services**

| When | What is sent | Where |
| --- | --- | --- |
| Automatic location in Malaysia | Your exact coordinates, to look up your prayer zone | Mihrab backend, which passes them to Waktu Solat |
| Nearby search | Your coordinates, once per search | Mihrab backend, which asks Overpass with the position rounded to three decimal places (about 100 m). If nothing is found it widens the radius and queries Overpass again, so one search can make up to four queries (3, 5, 10, then 25 km). Distances are measured from your exact position, which is not stored. |
| Downloading a timetable | The country, zone and year | Mihrab backend, which asks Waktu Solat or MUIS |
| Calculated Hijri dates | The month and year | Mihrab backend, which asks AlAdhan |

The backend does not store coordinates. It returns a generic error for invalid input, so a bad request does not echo your position back. The app does not ask for your name, email or phone number. Choosing your location by hand sends no coordinates.

Maps in Nearby are drawn by Apple Maps, so Apple's own privacy terms apply to the map view.

## Getting started

You need a Mac to run the iOS app. The backend runs on macOS or in Docker.

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) 3.50.1 and Xcode 27 with an iOS simulator. These are the versions CI uses.
- [uv](https://docs.astral.sh/uv/) 0.13.9 for the backend. It installs Python 3.13 for you.
- [Docker](https://www.docker.com/) with Compose, for PostgreSQL 17. You can run PostgreSQL another way if you prefer.

### 1. Start the backend

```bash
git clone https://github.com/AmalTomio/Mihrab-App.git
cd Mihrab-App

# Create your private settings file. It is ignored by Git.
cp backend/.env.example backend/.env
```

Open `backend/.env` and replace `change_me` with a password of your own. Use the same password in `POSTGRES_PASSWORD`, `DATABASE_URL` and `DOCKER_DATABASE_URL`.

```bash
# Start PostgreSQL (127.0.0.1:5433).
docker compose --env-file backend/.env up -d postgres

# Install the exact locked dependencies and create the database tables.
cd backend
uv sync --locked --dev
uv run alembic upgrade head

# Run the API on http://127.0.0.1:8010.
uv run uvicorn app.main:app --port 8010 --reload
```

Check it with `curl http://127.0.0.1:8010/api/v1/health`. The readiness check at `/api/v1/health/ready` also tests the database. Interactive API docs at `/docs` appear only when `DEBUG=true` in `backend/.env`.

**Or run the backend in Docker too**

```bash
# From the repository root.
docker compose --env-file backend/.env --profile fullstack up -d --build
docker compose --env-file backend/.env exec backend alembic upgrade head
```

The API is then on `http://127.0.0.1:8011`.

| Service | Address |
| --- | --- |
| API, running natively | `127.0.0.1:8010` |
| API, running in Docker | `127.0.0.1:8011` |
| PostgreSQL | `127.0.0.1:5433` |

All ports are bound to the loopback address, so nothing is exposed to your network.

### 2. Run the iOS app

```bash
cd mobile
flutter pub get
flutter run
```

Pick an iOS simulator when asked. The app looks for the API at `http://127.0.0.1:8010/api/v1/` by default. To point it elsewhere, set `API_BASE_URL`:

```bash
# Backend running in Docker
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8011/api/v1/
```

This setup is for the iOS simulator only. The backend listens on `127.0.0.1`, which a physical iPhone cannot reach, and running it on a physical device is not documented or tested. The app has been built and tested for iOS only.

## Tests and CI

Run these from a clean checkout. Each command matches what CI runs.

**Backend** (from `backend/`)

```bash
uv sync --locked --dev
uv run --locked ruff check app tests
uv run --locked ruff format --check app tests
uv run --locked mypy --strict app
uv run --locked pytest --cov=app --cov-fail-under=80
```

The `pytest` run needs `DATABASE_URL` to be set, which it is if you created `backend/.env`. Tests that use a real PostgreSQL database are skipped unless `MIHRAB_RUN_DB_TESTS=1` is set. Those tests write to the database, so point them at a disposable one, never at data you want to keep. To check migrations, run `uv run --locked alembic upgrade head` and then `uv run --locked alembic current --check-heads`.

**Mobile** (from `mobile/`)

```bash
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build ios --simulator --debug --no-pub
```

**What the two workflows check**

| Workflow | Runs | Checks |
| --- | --- | --- |
| [Backend CI](.github/workflows/backend-ci.yml) | Pushes and pull requests to `main`, or by hand | Locked install, Ruff lint and format, strict mypy, migrations on a disposable PostgreSQL 17, and the full test suite with real database tests and at least 80% coverage |
| [Flutter iOS CI](.github/workflows/mobile-ci.yml) | Pushes and pull requests to `main`, or by hand | Locked install, formatting, `flutter analyze`, the full Flutter test suite and a debug simulator build |

The status badges at the top of this page show the latest result on `main`. Tests use mocked provider responses, so they do not need the live services.

## Project structure

```text
.
├── backend/            FastAPI service (Python 3.13, managed with uv)
│   ├── app/
│   │   ├── api/        Versioned router under /api/v1
│   │   ├── core/       Settings and logging
│   │   ├── database/   Async SQLAlchemy engine
│   │   └── modules/    health, locations, timetables, hijri, mosques
│   ├── migrations/     Alembic migrations
│   └── tests/          Unit and integration tests
├── mobile/             Flutter iOS app
│   ├── lib/
│   │   ├── app/        Router and theme
│   │   ├── core/       Config, database, logging, network, time
│   │   ├── features/   One folder per feature (prayer, qibla, nearby, journal, ...)
│   │   └── l10n/       English and Malay strings
│   └── ios/            Native Swift: Qibla heading and Live Activities
├── compose.yaml        PostgreSQL, and the backend in Docker
├── PRD.md              Product requirements
└── .github/workflows/  The two CI workflows
```

## Architecture

- **App:** feature-first MVVM with Riverpod for state, GoRouter for navigation and Dio for HTTP. Widgets never call the network or the database directly: view models hold the screen state, repositories coordinate data, and the prayer and journal rules are plain Dart that can be tested alone. Timetables and the journal live in Drift (SQLite). Simple preferences use `SharedPreferences`.
- **Native iOS:** Swift for the true-north heading and for the Live Activity (ActivityKit and WidgetKit), reached through Flutter platform channels.
- **Backend:** a FastAPI modular monolith. Routers hand work to services, and provider classes turn each external response into Mihrab's own validated models. Annual timetables are cached in PostgreSQL through SQLAlchemy 2 and asyncpg, and a failed refresh never overwrites good data.
- **API:** versioned under `/api/v1`, with snake_case JSON and explicit timezones.

## Current limitations

- **No public release.** There is no App Store or TestFlight build. You build and run it yourself.
- **iOS only.** It has been built and tested for iOS, mostly on the simulator and an iPhone. There is no Android, web or desktop build.
- **No 2027 times for Selangor yet.** Selangor's three old zones (SGR01 to SGR03) are retired from 1 January 2027, and the provider has not published the replacement zones. Mihrab will not reuse the old zones' times for 2027, so those areas show an unavailable message for that year.
- **No official Hijri dates for Singapore.** The Singapore timetable has none, so the app shows calculated dates marked as such. Fasting and Ramadan reminders use official dates only, so they are not available for Singapore.
- **No walking or driving distances in Nearby.** Distances are straight-line only. No routing provider has been chosen, and the app does not guess a travel time.
- **Nearby depends on OpenStreetMap.** Coverage varies by area and opening hours are not shown.
- **Malay wording has not had a native-speaker review.**
- **Reminders are not guaranteed.** iOS decides when notifications arrive. The app plans seven days ahead, and opening it renews them.
- **Physical-device checks are limited.** The Prayer page, Settings, the compass and Live Activities were accepted on one iPhone, on a build from before the latest redesign. Everything else was checked on the simulator only.

## License

No licence has been chosen for this repository. The code is public so you can read it, but it is not licensed for reuse, copying or redistribution.
