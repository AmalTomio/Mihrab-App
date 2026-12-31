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
