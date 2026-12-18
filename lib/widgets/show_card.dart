import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/show.dart';
import '../providers/planner_provider.dart';
import 'poster.dart';

class ShowCard extends StatelessWidget {
  const ShowCard({super.key, required this.show, required this.onTap});
  final Show show;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final saved = context.watch<PlannerProvider>().saved(show.id);
    return Card(clipBehavior: Clip.antiAlias, margin: EdgeInsets.zero, child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Stack(fit: StackFit.expand, children: [Hero(tag: 'show-${show.id}', child: Poster(url: show.image)), Positioned(top: 6, right: 6, child: Material(color: Colors.black54, shape: const CircleBorder(), child: IconButton(tooltip: 'Watchlist', color: Colors.white, icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border), onPressed: () => context.read<PlannerProvider>().toggleShow(show))))])), Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(show.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('${show.rating == 0 ? '—' : show.rating.toStringAsFixed(1)} ★  •  ${show.genres.isEmpty ? 'TV' : show.genres.first}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall)]))])));
  }
}
