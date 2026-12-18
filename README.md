# CINETRACK · Series discovery and screening planner

![CINETRACK brand mark](assets/brand.png)

An independent Flutter Android series discovery and personal cinema planner with a midnight-purple interface. TVmaze supplies series and episode metadata (https://www.tvmaze.com/api, CC BY-SA). Venues, schedules, seat inventory and payments are fictional local simulations; reservations are not valid for cinema admission.

![Original campaign background](assets/hero.jpg)

## Premium design · V4

### New downloadable documents and contact

- Download a branded PDF locally from the saved receipt or ticket detail, even offline. On web the browser starts a download; on Android/iOS the system Save As picker lets the user choose where to save. A native picker may be cancelled.
- WhatsApp support uses the owner's supplied public contact number, stored in `lib/services/contact_service.dart`. It opens a prefilled message; sending is always the user's choice. Only the order/reservation reference is included, not the customer address or name.
- Responsive Help & FAQ footer, accessible at the end of the catalog, profile and document detail. Load more reveals further catalog items; search still covers the complete API feed.
- PDF generation uses the locally bundled DejaVu font with its license in assets. New packages: pdf, file_saver and url_launcher.
- The ticket contains a demo-reference QR code (qr_flutter and pdf BarcodeWidget). It is not a real admission ticket.
- V4 requires Dart 3.12 or newer (Flutter 3.47 includes Dart 3.13). Run `flutter pub get` after updating.
- Test PDF bytes, URL encoding and footer sizing with `flutter test test/export_contact_test.dart`.

## Original premium design

- Original, locally bundled editorial hero photography generated specifically for this project.
- Responsive desktop top navigation and mobile bottom navigation with live state badges.
- Cohesive Material 3 light and dark themes, refined cards, search and filters, explicit refresh button and pull-to-refresh.
- The main banner and navigation are available offline; live catalog content still has its own loading, success and Retry states.
- The V2 checkout/booking flow, local persistence, REST APIs and native bonus features are retained.

The new design is independent of MILKO (only used as visual inspiration). No MILKO images or text are reused. Responsive hero tests are supplied; run them on your Flutter installation.

## Start the project

**Already have `~/Downloads/cinetrack_final`?** Extract this archive, open Terminal in the new `cinetrack_v4_source` folder, and run:

```sh
bash update_existing.sh ~/Downloads/cinetrack_final
cd ~/Downloads/cinetrack_final
flutter analyze
flutter test
```

Your original source is backed up; native platform folders and Git history are preserved. Use your actual project path if different.

**Fresh install:** In the extracted source folder:

```sh
bash setup.sh
cd ../cinetrack_final
flutter analyze
flutter test
flutter devices
flutter run -d <device-id>
```

The source bundle includes a setup script rather than generated native project files. Requires current Flutter stable, Python 3 and Android Studio. The script creates Android/web, configures Internet permission, deeplink, branding and native splash. It will not overwrite an existing target.

For Safari preview: `flutter run -d web-server`, open the printed localhost URL. Native Android is needed for the assessed run unless the instructor allows web. Start an emulator via Android Studio Device Manager; select its device ID from `flutter devices`.

## Features & flow

- **Discover:** cinema hero, responsive navigation, real series from TVmaze, featured carousel, search with 350 ms debounce, genres, rating sort, responsive grid, Hero and Pull-to-Refresh.
- **Details:** series information, seasons and real API episode lists; mark watched episodes, see progress, add to watchlist.
- **Screening planner:** fictional cinema selection, date in the next seven days, session time, interactive 30-seat plan, fixed demo seat prices (1800/2200/2800 KZT depending on cinema), name validation and confirmation.
- **Electronic ticket:** receipt with unique reservation reference, venue, date, time, seats, guest and amount. No real admission or payment is provided. The ticket is saved locally and displayed in My tickets.
- **My tickets:** list of reservations, open ticket, cancel with confirmation, seats become available again. A seat conflict is checked by show, venue, date and time.
- **Watchlist:** persistent series and watched episode counts. Badges update immediately.
- **Cinema club:** persistent theme, progress goal and encrypted private diary.

## Rubric map

| Criterion | Evidence |
|---|---|
| Architecture (15) | models, providers, services, screens, widgets; typed Dart, const widgets; public repo with 10+ genuine commits and README screenshots is still your submission responsibility |
| UI/UX (20) | Discover → Detail → Screening planner → Electronic ticket, Watchlist/Tickets/Profile; responsive grids, scrolling, Hero, PageView, RefreshIndicator |
| State (20) | PlannerProvider, CatalogProvider, ThemeProvider; immutable snapshot updates, watch/read, shared badges and progress |
| Networking (20) | HTTP API, Show.fromJson safe numeric rating, Booking.fromJson safe numeric price, loading/success/error/retry; TVmaze has no product price field |
| Storage (15) | preloaded theme and JSON catalog/watchlist/episodes/tickets; real force-kill/restart test must be demonstrated |
| Defense (10) | 3-minute native demonstration, DEFENSE.md Q&A |
| Bonus (+10) | secure diary, app_links custom scheme, 350 ms search timer, native app icon/splash |

## Technology

```text
lib/
  main.dart
  models/      # Show, Episode, Booking
  providers/   # Catalog, Planner, Theme
  services/    # HTTP, JSON disk storage, encrypted diary
  screens/     # Discover, detail, watchlist, planner, ticket, ticket list, profile
  widgets/     # brand theme, posters, series cards, state panel
test/         # models, persistence and session-specific booking tests
```

Packages: provider, http, shared_preferences, flutter_secure_storage, app_links; development: flutter_test, flutter_lints, flutter_launcher_icons, flutter_native_splash. See pubspec.yaml.

API: `https://api.tvmaze.com/shows?page=0`, `/shows/{id}` and `/shows/{id}/episodes`. Loading, success, cache and Error/Retry handled in CatalogProvider/DiscoverScreen. Episode loading is via FutureBuilder. TVmaze does not offer product prices: the correct domain model is Show and its nullable numeric rating is safely converted to double. Booking.fromJson converts the fictional ticket price with `(json['price'] as num).toDouble()`. Explain this distinction; do not claim cloud ticket prices.

Offline catalog metadata, watchlist, watched IDs, bookings and theme are saved. Images and episode lists may require internet; watched IDs persist even if the episode list cannot load offline.

## Native deep link

```sh
adb shell am start -a android.intent.action.VIEW -d 'narxoz://cinema/show/1' kz.narxoz.cinetrack_final
```

The address is domain-specific. Test both cold and warm launch.

## Required verification before defense

- [ ] `flutter analyze` and `flutter test` pass on your installed SDK; fix actual diagnostics.
- [ ] Run native Android; verify splash/icon, live API, series detail and episodes.
- [ ] Set small phone and tablet sizes; check scrollable screens, seat picker, receipt, no RenderFlex overflow.
- [ ] Save watchlist, mark an episode; badges and progress update.
- [ ] Choose venue/date/time, select several seats, enter fictional guest, confirm, open My tickets. Same session seats are blocked; other dates/venues stay available. Cancel and confirm seats are available again.
- [ ] Toggle theme, save watchlist, progress, booking, secure diary; force-stop and reopen; data persists.
- [ ] Disconnect internet then pull-to-refresh (offline cache/error and Retry); reconnect and retry. Test fresh install offline separately.
- [ ] Test native deep link, secure diary, icon and splash.
- [ ] Capture real screenshots and authentic test results.

## GitHub

Create a separate public repository from LUNA MODE. Preserve genuine history if you already have one; add at least 10 meaningful development commits during real work and testing, not fabricated dates/history. Add screenshots of actual native runs (Discover, Detail, Watchlist, Screening planner, Electronic ticket, Profile, offline Retry). Save them in `screenshots/` and add links in README. The brand illustration above is not a running screenshot.

Suggested genuine milestones: typed models, API, state providers, discovery and detail UI, episode tracker, persistence, cinema/date/session selection, seat conflict validation, tickets and cancellation, test improvements, docs/screenshots. Follow instructor policy on AI assistance.

## Validation status

The source and tests were prepared and statically reviewed, but no Flutter/Dart SDK or Android emulator was available in the packaging environment. No successful analyzer, runtime, native storage, deep-link or network execution is claimed. Run the checklist on your Mac.
