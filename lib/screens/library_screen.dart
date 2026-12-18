import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/planner_provider.dart';
import '../widgets/poster.dart';
import '../widgets/state_panel.dart';
import 'detail_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final shows = planner.watchlist;
    return ListView(padding: const EdgeInsets.all(16), children: [Text('Your watch plan', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 12), Card(child: Padding(padding: const EdgeInsets.all(20), child: Wrap(spacing: 28, runSpacing: 12, children: [Text('${shows.length}\nSaved series', style: Theme.of(context).textTheme.titleLarge), Text('${planner.watchedCount}\nEpisodes watched', style: Theme.of(context).textTheme.titleLarge)]))), const SizedBox(height: 12), if (shows.isEmpty) const StatePanel(message: 'Save a series in Discover to build your watch plan.'), ...shows.map((s) => Card(child: ListTile(contentPadding: const EdgeInsets.all(10), leading: SizedBox(width: 44, height: 60, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: Poster(url: s.image))), title: Text(s.title), subtitle: Text('${planner.progress(s.id)} episodes watched'), trailing: IconButton(tooltip: 'Remove from watchlist', onPressed: () => context.read<PlannerProvider>().toggleShow(s), icon: const Icon(Icons.bookmark_remove_outlined)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(show: s))))))]);
  }
}
