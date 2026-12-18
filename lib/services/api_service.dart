import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/show.dart';
import '../models/episode.dart';

class ApiService {
  const ApiService({this.client});
  final http.Client? client;
  Future<dynamic> _get(String path) async {
    final uri = Uri.parse('https://api.tvmaze.com/$path');
    final response = await (client == null ? http.get(uri) : client!.get(uri)).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }
  Future<List<Show>> shows() async {
    final data = await _get('shows?page=0') as List;
    return data.map((e) => Show.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }
  Future<Show> show(int id) async => Show.fromJson(Map<String, dynamic>.from(await _get('shows/$id') as Map));
  Future<List<Episode>> episodes(int id) async {
    final data = await _get('shows/$id/episodes') as List;
    return data.map((e) => Episode.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }
}
