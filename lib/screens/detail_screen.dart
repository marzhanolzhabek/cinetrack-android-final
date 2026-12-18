import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/show.dart';
import '../models/episode.dart';
import '../providers/planner_provider.dart';
import '../services/api_service.dart';
import '../widgets/poster.dart';
import 'booking_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.show, this.hero = false});
  final Show show;
  final bool hero;
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}
class _DetailScreenState extends State<DetailScreen> {
  late Future<List<Episode>> _episodes;
  int? _season;
  @override
  void initState() { super.initState(); _episodes = const ApiService().episodes(widget.show.id); }
  @override
  Widget build(BuildContext context) {
    final show = widget.show;
    final planner = context.watch<PlannerProvider>();
    final poster = Poster(url: show.image);
    return Scaffold(appBar: AppBar(title: Text(show.title, maxLines: 1, overflow: TextOverflow.ellipsis), actions: [IconButton(tooltip: 'Watchlist', onPressed: () => context.read<PlannerProvider>().toggleShow(show), icon: Icon(planner.saved(show.id) ? Icons.bookmark : Icons.bookmark_border))]), body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: SizedBox(width: 180, height: 260, child: ClipRRect(borderRadius: BorderRadius.circular(20), child: widget.hero ? Hero(tag: 'show-${show.id}', child: poster) : poster))), const SizedBox(height: 18), Text(show.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 6, children: [Chip(label: Text('★ ${show.rating.toStringAsFixed(1)}')), Chip(label: Text(show.status)), if (show.premiered.isNotEmpty) Chip(label: Text(show.premiered.split('-').first)), ...show.genres.map((g) => Chip(label: Text(g)))]), const SizedBox(height: 12), Text(show.summary), const SizedBox(height: 16), Wrap(spacing: 10, runSpacing: 8, children: [FilledButton.icon(onPressed: () => context.read<PlannerProvider>().toggleShow(show), icon: Icon(planner.saved(show.id) ? Icons.check : Icons.add), label: Text(planner.saved(show.id) ? 'In watchlist' : 'Plan to watch')), OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(show: show))), icon: const Icon(Icons.confirmation_number_outlined), label: const Text('Screening demo'))]), const SizedBox(height: 24), Text('Episode tracker', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8),
      FutureBuilder<List<Episode>>(future: _episodes, builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) { return const Center(child: CircularProgressIndicator()); }
        if (snapshot.hasError) { return Column(children: [const Text('Could not load episodes.'), TextButton(onPressed: () => setState(() => _episodes = const ApiService().episodes(show.id)), child: const Text('Retry'))]); }
        final episodes = snapshot.data ?? [];
        if (episodes.isEmpty) { return const Text('No episodes listed.'); }
        final seasons = episodes.map((e) => e.season).toSet().toList()..sort();
        final selected = seasons.contains(_season) ? _season! : seasons.first;
        final current = episodes.where((e) => e.season == selected).toList();
        final count = episodes.where((e) => planner.watched(show.id, e.id)).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$count / ${episodes.length} episodes watched'), const SizedBox(height: 6), LinearProgressIndicator(value: count / episodes.length), const SizedBox(height: 12), DropdownButton<int>(value: selected, items: seasons.map((s) => DropdownMenuItem(value: s, child: Text('Season $s'))).toList(), onChanged: (v) => setState(() => _season = v)), ...current.map((e) => CheckboxListTile(contentPadding: EdgeInsets.zero, value: planner.watched(show.id, e.id), onChanged: (_) => context.read<PlannerProvider>().toggleEpisode(show, e.id), title: Text('${e.number}. ${e.name}'), subtitle: Text('${e.airdate} • ${e.runtime == 0 ? 'Unknown runtime' : '${e.runtime} min'}')))]);
      }), const SizedBox(height: 16), const Text('Source: TVmaze • CC BY-SA'),
    ])))));
  }
}
