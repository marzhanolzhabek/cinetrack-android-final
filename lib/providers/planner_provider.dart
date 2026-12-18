import 'package:flutter/foundation.dart';
import '../models/show.dart';
import '../models/booking.dart';
import '../services/storage_service.dart';

class PlannerProvider extends ChangeNotifier {
  PlannerProvider(this.storage) {
    try {
      for (final raw in storage.readList('watchlist')) {
        final show = Show.fromJson(Map<String, dynamic>.from(raw as Map));
        _watchlist[show.id] = show;
      }
      for (final raw in storage.readList('watched')) {
        final item = Map<String, dynamic>.from(raw as Map);
        _watched[(item['show'] as num).toInt()] = (item['episodes'] as List).map((e) => (e as num).toInt()).toSet();
      }
      _bookings = storage.readList('bookings').map((e) => Booking.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) { /* Invalid persisted records are ignored. */ }
  }
  final StorageService storage;
  Map<int, Show> _watchlist = {};
  Map<int, Set<int>> _watched = {};
  List<Booking> _bookings = [];
  bool _bookingBusy = false;
  bool get bookingBusy => _bookingBusy;
  String? storageError;
  List<Show> get watchlist => List.unmodifiable(_watchlist.values);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  int get watchedCount => _watched.values.fold(0, (total, ids) => total + ids.length);
  int progress(int showId) => _watched[showId]?.length ?? 0;
  bool saved(int id) => _watchlist.containsKey(id);
  bool watched(int showId, int episodeId) => _watched[showId]?.contains(episodeId) ?? false;

  Set<String> reservedSeats({required int showId, required String title, required String cinema, required String date, required String time}) =>
    _bookings.where((b) => (b.showId == showId || (b.showId == 0 && b.title == title)) &&
      b.cinema == cinema && b.date == date && b.time == time).expand((b) => b.seats).toSet();

  Future<void> _save(String key, List<dynamic> data) async {
    try { await storage.saveList(key, data); storageError = null; }
    catch (_) { storageError = 'Could not save changes on this device.'; }
    notifyListeners();
  }

  Future<void> toggleShow(Show show) async {
    final updated = Map<int, Show>.of(_watchlist);
    if (saved(show.id)) { updated.remove(show.id); } else { updated[show.id] = show; }
    _watchlist = updated;
    notifyListeners(); await _save('watchlist', _watchlist.values.map((e) => e.toJson()).toList());
  }
  Future<void> toggleEpisode(Show show, int episodeId) async {
    final ids = Set<int>.of(_watched[show.id] ?? const <int>{});
    if (!ids.add(episodeId)) ids.remove(episodeId);
    _watched = {..._watched, show.id: ids};
    notifyListeners(); await _save('watched', _watched.entries.map((e) => {'show': e.key, 'episodes': e.value.toList()}).toList());
  }

  Future<bool> book(Booking booking) async {
    if (_bookingBusy || booking.seats.isEmpty) return false;
    final conflict = reservedSeats(showId: booking.showId, title: booking.title, cinema: booking.cinema, date: booking.date, time: booking.time);
    if (booking.seats.any(conflict.contains)) return false;
    _bookingBusy = true; notifyListeners();
    try {
      final updated = [booking, ..._bookings];
      await storage.saveList('bookings', updated.map((e) => e.toJson()).toList());
      _bookings = updated; storageError = null;
      return true;
    } catch (_) { storageError = 'Could not save reservation. Please retry.'; return false; }
    finally { _bookingBusy = false; notifyListeners(); }
  }
  Future<bool> cancel(String id) async {
    if (_bookingBusy) return false;
    _bookingBusy = true; notifyListeners();
    try {
      final updated = _bookings.where((e) => e.id != id).toList();
      await storage.saveList('bookings', updated.map((e) => e.toJson()).toList());
      _bookings = updated; storageError = null;
      return true;
    } catch (_) { storageError = 'Could not cancel reservation.'; return false; }
    finally { _bookingBusy = false; notifyListeners(); }
  }
}
