class Show {
  const Show({required this.id, required this.title, required this.image,
    required this.genres, required this.rating, required this.summary,
    required this.status, required this.premiered});
  final int id;
  final String title, image, summary, status, premiered;
  final List<String> genres;
  final double rating;

  factory Show.fromJson(Map<String, dynamic> json) {
    final image = json['image'];
    final rating = json['rating'];
    return Show(
      id: (json['id'] as num).toInt(),
      title: json['name'] as String? ?? 'Untitled',
      image: image is Map ? (image['original'] ?? image['medium'] ?? '').toString() : '',
      genres: (json['genres'] as List? ?? []).map((e) => e.toString()).toList(),
      rating: rating is Map && rating['average'] is num
          ? (rating['average'] as num).toDouble() : 0,
      summary: (json['summary'] as String? ?? 'No synopsis available.').replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&amp;', '&').replaceAll('&nbsp;', ' '),
      status: json['status'] as String? ?? 'Unknown',
      premiered: json['premiered'] as String? ?? '',
    );
  }
  Map<String, dynamic> toJson() => {'id': id, 'name': title, 'image': {'original': image}, 'genres': genres, 'rating': {'average': rating}, 'summary': summary, 'status': status, 'premiered': premiered};
}
