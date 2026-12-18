# CINETRACK · 3-minute defense (simple English)

Hello. My project is CineTrack, a Flutter TV series discovery and screening planner. I use the real TVmaze REST API for series and episode information. The app has Loading, Success, Error and Retry states.

On the Discover page I can search, filter by genre, sort by rating or swipe featured shows. I open a show, select a season, mark episodes as watched and add the show to my watchlist. PlannerProvider shares the data across screens. When I change the watchlist, notifyListeners updates the badge.

Next, I use Screening planner. I select a fictional cinema, date and session. I can choose free seats, enter a demo name, check the total and confirm. My app checks for duplicate seats in the same show, venue, date and time. It displays an electronic demo ticket. I can find my tickets and cancel a reservation. This is a local simulation, not real payment or a real cinema service.

I use SharedPreferences and JSON to store the theme, catalog information, watched episodes, watchlist and tickets. The cinema diary uses secure storage. I will fully close the application and reopen it to demonstrate persistence.

The app also uses Hero, PageView, RefreshIndicator, responsive grids, a 350 ms search debounce, a custom icon and splash, and native deep links.

## Code defense
- `main.dart`: preload theme and saved data, initialize Provider, runApp.
- `models/show.dart`: Show.fromJson uses safe numeric parsing for rating. TVmaze has no price.
- `models/booking.dart`: Booking.fromJson safely converts local ticket price with num.toDouble.
- `providers/planner_provider.dart`: shared state, new list/map updates, unmodifiable getters, notifyListeners, session-specific seat conflict.
- `screens/shell_screen.dart`: watches planner; changes badges.
- `screens/booking_screen.dart`: venue, date, time, seat grid, form validation, confirmation.
- `screens/ticket_detail_screen.dart`: receipt with reservation ID and cancellation.
- `services/api_service.dart` / `providers/catalog_provider.dart`: API async GET, HTTP status, timeout, Error/Retry.
- `services/storage_service.dart`: JSON write and decode. Theme & user state load before runApp.
- `services/private_storage.dart`: private diary uses native secure storage.

## Likely questions
- Why Provider? It shares data between screens. notifyListeners tells listening widgets to rebuild.
- Why immutable lists? Widgets cannot modify the provider data without notifying listeners.
- watch vs read? watch listens in build; read accesses the provider in callbacks.
- Why convert num to double? The API or JSON may contain either an integer or a decimal number.
- Where does price come from? Fictional screening prices; TVmaze provides series metadata only.
- Can I watch the series? No, this is a tracker, not a streaming platform.
- How do duplicate reservations work? Booked seats are blocked for the same show, cinema, date and time.
- What happens offline? Saved metadata and state remain; images and episode downloads may need internet.
- Why load theme before runApp? Avoid displaying an incorrect theme on the first screen.
- Is the electronic ticket real? No, it is a local student demo.

Use your actual native results and real GitHub link for the defense.


## V4 additional questions

**How do you export a document?** The PDF service creates a typed document from the saved model using the pdf package, bundled fonts and no network request. file_saver starts a browser download or the native save picker. The button shows progress and handles errors.

**How does the WhatsApp button work?** contact_service.dart safely builds an HTTPS wa.me URI with an encoded message. url_launcher opens WhatsApp and the user decides whether to send. The message includes a reference only, not contact or delivery details.

**What happens offline?** PDF export uses only saved model data and a bundled font; it works without the API. WhatsApp requires an internet connection and the user handles sending in WhatsApp.
