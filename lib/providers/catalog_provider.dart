import 'package:flutter/foundation.dart';
import '../models/show.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this.api, this.storage) {
    try { _shows = storage.readList('catalog').map((e) => Show.fromJson(Map<String, dynamic>.from(e as Map))).toList(); } catch (_) { _shows = []; }
  }
  final ApiService api;
  final StorageService storage;
  List<Show> _shows = [];
  List<Show> get shows => List.unmodifiable(_shows);
  bool loading = false;
  String? error;
  Future<void> load() async {
    if (loading) { return; }
    loading = true; error = null; notifyListeners();
    try {
      _shows = await api.shows();
      await storage.saveList('catalog', _shows.map((e) => e.toJson()).toList());
    } catch (e) { error = 'Could not refresh catalog. Check your connection.'; }
    finally { loading = false; notifyListeners(); }
  }
  Future<Show> byId(int id) async {
    for (final show in _shows) { if (show.id == id) { return show; } }
    return api.show(id);
  }
}
