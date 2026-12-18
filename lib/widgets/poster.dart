import 'package:flutter/material.dart';

class Poster extends StatelessWidget {
  const Poster({super.key, required this.url, this.fit = BoxFit.cover});
  final String url;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest, child: const Center(child: Icon(Icons.movie_outlined, size: 36)));
    if (url.isEmpty) { return fallback; }
    return Image.network(url, fit: fit, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => fallback, loadingBuilder: (_, child, progress) => progress == null ? child : fallback);
  }
}
