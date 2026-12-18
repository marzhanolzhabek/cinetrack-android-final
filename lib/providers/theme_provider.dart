import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this.storage): _dark = storage.dark;
  final StorageService storage;
  bool _dark;
  bool get dark => _dark;
  ThemeMode get mode => dark ? ThemeMode.dark : ThemeMode.light;
  Future<void> setDark(bool value) async {
    final previous = _dark;
    _dark = value; notifyListeners();
    try { await storage.setDark(value); }
    catch (_) { _dark = previous; notifyListeners(); rethrow; }
  }
}
