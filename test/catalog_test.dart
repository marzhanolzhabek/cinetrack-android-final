import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinetrack_final/providers/catalog_provider.dart';
import 'package:cinetrack_final/services/api_service.dart';
import 'package:cinetrack_final/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('catalog success, cache and retry after HTTP error', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    var fail = false;
    final api = ApiService(client: MockClient((_) async => fail ? http.Response('failure', 500) :
      http.Response(jsonEncode([{'id': 1, 'name': 'Demo', 'rating': {'average': 8}}]), 200)));
    final catalog = CatalogProvider(api, storage);
    await catalog.load();
    expect(catalog.shows.single.rating, 8.0);
    expect(catalog.error, isNull);
    fail = true;
    await catalog.load();
    expect(catalog.error, isNotNull);
    expect(catalog.shows.single.id, 1);
    final restored = CatalogProvider(api, storage);
    expect(restored.shows.single.id, 1);
    fail = false;
    await restored.load();
    expect(restored.error, isNull);
    catalog.dispose();
    restored.dispose();
  });
}
