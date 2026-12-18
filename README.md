<p align="center">
  <img src="assets/brand.png" alt="CINETRACK logo" width="92">
</p>

<h1 align="center">CINETRACK</h1>
<p align="center">Series discovery, watchlist & cinema screening planner</p>
<p align="center">
  <a href="https://dulcet-moxie-64ab05.netlify.app/">Open live web demo</a>
</p>

## Overview

CINETRACK is a Flutter application created for the Android final project. It lets users discover TV series, track their viewing progress, save favorites and plan a cinema visit through a simulated ticket reservation system.

The same Flutter codebase supports a responsive web interface. The published demo runs in a browser on desktop and mobile.

## Screenshots

Actual screenshots from the deployed web application.

| Discover | Series catalog |
| --- | --- |
| ![Discover screen](screenshots/discover.jpg) | ![Series catalog](screenshots/catalog.jpg) |
| **Series details and episode tracker** | **Screening planner and seat selection** |
| ![Series details](screenshots/details.jpg) | ![Screening planner](screenshots/booking.jpg) |

## Features

- **Discover:** live TV series, featured carousel, genre filters, rating sorting and debounced search.
- **Series details:** ratings, summaries, seasons and episodes, with a viewing progress tracker.
- **Watchlist:** save favorite series and synchronize changes across screens.
- **Screening planner:** select a cinema, date, session and seats; enter a guest name and confirm a demo reservation.
- **Tickets:** open or cancel reservations, view a QR reference and download a PDF ticket.
- **Profile:** light/dark theme, progress goals, private diary and WhatsApp support.
- **Offline persistence:** saved watchlist, watched episode IDs, bookings, theme and cached catalog data.
- **Responsive UI:** desktop and mobile navigation, Hero animation, PageView carousel and pull-to-refresh.

Reservations, venues, schedules and prices are simulated. No real payment or cinema admission is provided.

## Architecture

```text
lib/
├── main.dart             # App initialization and navigation
├── models/              # Show, Episode, Booking
├── providers/           # Catalog, Planner and Theme providers
├── screens/             # Discover, details, watchlist, booking, tickets, profile
├── services/            # REST API, storage, PDF export and contact
└── widgets/             # Reusable cards, banners, themes and state panels
assets/                  # Branding and fonts
test/                    # Unit and widget tests
web/                     # Flutter web platform
```

The project separates data models, UI, shared state and service logic. Dart null safety and typed models are used throughout.

## Technologies

| Technology | Purpose |
| --- | --- |
| Flutter / Dart | Cross-platform UI and application logic |
| Provider / ChangeNotifier | Centralized state and cross-screen updates |
| http | Asynchronous REST API requests |
| shared_preferences | Local JSON persistence and theme settings |
| flutter_secure_storage | Native encrypted private diary storage |
| app_links | Native deep link handling |
| pdf / file_saver / qr_flutter | Downloadable demo tickets and QR references |
| url_launcher | WhatsApp contact |
| flutter_launcher_icons / flutter_native_splash | Native app branding |

## REST API

Series and episode data are supplied by the public [TVmaze API](https://www.tvmaze.com/api).

| Endpoint | Purpose |
| --- | --- |
| `GET /shows?page=0` | Load series catalog |
| `GET /shows/{id}` | Load series details |
| `GET /shows/{id}/episodes` | Load episodes |

Base URL: `https://api.tvmaze.com`

API responses are parsed into typed Dart objects using `fromJson()`. Series ratings are safely converted from numeric JSON values. Ticket prices are local demo values, converted using `(json['price'] as num).toDouble()` in the Booking model.

The network UI supports loading, success and error with Retry. Cached catalog data can remain visible offline; new episode requests and external images may require an internet connection.

## State and local storage

The app initializes its saved theme and storage before `runApp()`. CatalogProvider, PlannerProvider and ThemeProvider extend ChangeNotifier. Widgets subscribe with `context.watch()` and trigger actions with `context.read()`.

Watchlist entries, viewed episode IDs, demo tickets and theme preferences are saved locally. The private diary uses secure storage on supported native platforms.

## Getting started

Requirements: Flutter with Dart 3.12 or newer, and Android Studio for native Android development.

```bash
git clone https://github.com/marzhanolzhabek/cinetrack-android-final.git
cd cinetrack-android-final
flutter pub get
flutter run -d web-server
```

Open the local address printed in the terminal. If the web platform is missing, run `flutter create --platforms=web .` before running the web server.

### Android

This source repository includes a setup script for generating Android platform configuration in a separate project directory.

```bash
bash setup.sh
cd ../cinetrack_final
flutter devices
```

Start an Android emulator or connect an Android device, then run:

```bash
flutter run -d DEVICE_ID
```

Replace DEVICE_ID with the ID returned by `flutter devices`. The setup script configures native branding, Internet permission and deep links. It does not overwrite an existing generated project.

### Build for web

```bash
flutter build web --release
```

The release output is generated in `build/web/`.

## Testing

```bash
flutter analyze
flutter test
```

The repository includes model, booking, catalog, export and responsive widget tests. The web release is deployed and the published interface has been opened and inspected. Full native Android execution, force-stop/restart persistence and native deep linking still require verification on a device.

## Credits

TV series and episode metadata are provided by [TVmaze](https://www.tvmaze.com/) under its CC BY-SA terms. The bundled DejaVu font license is available in `assets/FONT_LICENSE.txt`.
