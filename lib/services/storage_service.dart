import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  const StorageService(this.prefs);
  final SharedPreferences prefs;
  bool get dark => prefs.getBool('dark') ?? true;
  Future<void> setDark(bool value) async {
    if (!await prefs.setBool('dark', value)) throw StateError('Could not save theme');
  }
  List<dynamic> readList(String key) {
    try { return jsonDecode(prefs.getString(key) ?? '[]') as List; }
    catch (_) { return []; }
  }
  Future<void> saveList(String key, List<dynamic> value) async {
    if (!await prefs.setString(key, jsonEncode(value))) throw StateError('Could not save $key');
  }
}
