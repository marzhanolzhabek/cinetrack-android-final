class Episode {
  const Episode({required this.id, required this.name, required this.season, required this.number, required this.airdate, required this.runtime});
  final int id, season, number, runtime;
  final String name, airdate;
  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: (json['id'] as num).toInt(), name: json['name'] as String? ?? 'Episode',
    season: (json['season'] as num?)?.toInt() ?? 0,
    number: (json['number'] as num?)?.toInt() ?? 0,
    runtime: (json['runtime'] as num?)?.toInt() ?? 0,
    airdate: json['airdate'] as String? ?? '',
  );
}
