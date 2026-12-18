import '../widgets/contact_footer.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/show.dart';
import '../providers/catalog_provider.dart';
import '../widgets/show_card.dart';
import '../widgets/hero_banner.dart';
import '../widgets/poster.dart';
import '../widgets/state_panel.dart';
import 'detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}
class _DiscoverScreenState extends State<DiscoverScreen> {
  Timer? _timer;
  String _query = '', _genre = 'All';
  bool _topRated = false;
  int _page = 0;
  int _visibleLimit = 24;
  final _catalogKey = GlobalKey();
  void _explore() {
    final target = _catalogKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    }
  }
  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
  void _open(Show show, {bool hero = true}) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(show: show, hero: hero)));
  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final all = catalog.shows;
    final genres = ['All', ...(all.expand((s) => s.genres).toSet().toList()..sort())];
    final featured = all.where((s) => s.image.isNotEmpty && s.rating >= 8).take(5).toList();
    final filtered = all.where((s) => (_genre == 'All' || s.genres.contains(_genre)) && ('${s.title} ${s.genres.join(' ')}'.toLowerCase().contains(_query))).toList();
    if (_topRated) { filtered.sort((a,b) => b.rating.compareTo(a.rating)); }
    final visible = filtered.take(_visibleLimit).toList();
    return RefreshIndicator(onRefresh: () => context.read<CatalogProvider>().load(), child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 8), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        HeroBanner(onExplore: _explore),
        const SizedBox(height: 30),
        Row(children: [
          Expanded(child: Text('Discover series', key: _catalogKey,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.7))),
          IconButton(tooltip: 'Refresh catalog', onPressed: () => context.read<CatalogProvider>().load(),
            icon: const Icon(Icons.refresh_rounded)),
        ]),
        const SizedBox(height: 12),
        if (catalog.loading && all.isNotEmpty) const LinearProgressIndicator(),
        if (catalog.error != null && all.isNotEmpty) Card(child: ListTile(leading: const Icon(Icons.cloud_off), title: const Text('Offline • saved catalog'), trailing: TextButton(onPressed: () => context.read<CatalogProvider>().load(), child: const Text('Retry')))),
        if (featured.isNotEmpty) ...[SizedBox(height: MediaQuery.sizeOf(context).width >= 720 ? 270 : 220, child: PageView.builder(itemCount: featured.length, onPageChanged: (i) => setState(() => _page = i), itemBuilder: (_, i) { final s = featured[i]; return InkWell(onTap: () => _open(s, hero: false), child: ClipRRect(borderRadius: BorderRadius.circular(22), child: Stack(fit: StackFit.expand, children: [ColoredBox(color: const Color(0xFF24213D)), Align(alignment: Alignment.centerRight, child: FractionallySizedBox(widthFactor: .55, child: Poster(url: s.image))), const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16182B), Color(0xEE16182B), Color(0x0016182B)], stops: [0,.42,1]))), Align(alignment: Alignment.bottomLeft, child: Padding(padding: const EdgeInsets.all(18), child: FractionallySizedBox(widthFactor: .72, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('FEATURED SERIES', style: TextStyle(color: Color(0xFFB7A9FF), fontWeight: FontWeight.bold, fontSize: 11)), const SizedBox(height: 6), Text(s.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text('★ ${s.rating.toStringAsFixed(1)}  •  Explore now', style: const TextStyle(color: Colors.white70))]))))]))); })), const SizedBox(height: 8), Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(featured.length, (i) => AnimatedContainer(duration: const Duration(milliseconds: 200), margin: const EdgeInsets.symmetric(horizontal: 3), width: i == _page ? 20 : 7, height: 7, decoration: BoxDecoration(color: i == _page ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(8)))))],
        const SizedBox(height: 16), TextField(onChanged: (value) { _timer?.cancel(); _timer = Timer(const Duration(milliseconds: 350), () { if (mounted) { setState(() { _query = value.trim().toLowerCase(); _visibleLimit = 24; }); } }); }, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search series or genre', filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none))),
        const SizedBox(height: 8), SizedBox(height: 46, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: genres.length, separatorBuilder: (_, __) => const SizedBox(width: 8), itemBuilder: (_, i) => ChoiceChip(label: Text(genres[i]), selected: _genre == genres[i], onSelected: (_) => setState(() { _genre = genres[i]; _visibleLimit = 24; })))),
        Row(children: [Expanded(child: Text('${filtered.length} titles', style: Theme.of(context).textTheme.titleMedium)), IconButton(tooltip: _topRated ? 'Default order' : 'Top rated', onPressed: () => setState(() => _topRated = !_topRated), icon: Icon(_topRated ? Icons.star : Icons.sort))]),
      ]))),
      if (catalog.loading && all.isEmpty)
        const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(42), child: Center(child: CircularProgressIndicator())))
      else if (catalog.error != null && all.isEmpty)
        SliverToBoxAdapter(child: StatePanel(message: catalog.error!, retry: () => context.read<CatalogProvider>().load()))
      else if (filtered.isEmpty)
        const SliverToBoxAdapter(child: StatePanel(message: 'No matching titles. Try another genre.')),
      SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), sliver: SliverGrid(delegate: SliverChildBuilderDelegate((_, i) => ShowCard(show: visible[i], onTap: () => _open(visible[i])), childCount: visible.length), gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 235 + (MediaQuery.textScalerOf(context).scale(14)-14).clamp(0,100).toDouble()*5, mainAxisExtent: 302 + (MediaQuery.textScalerOf(context).scale(14)-14).clamp(0,100).toDouble()*5, crossAxisSpacing: 14, mainAxisSpacing: 16))),
      if (visible.length < filtered.length)
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(16), child: Center(
          child: OutlinedButton.icon(onPressed: () => setState(() => _visibleLimit += 24),
            icon: const Icon(Icons.expand_more), label: Text('Load more (${visible.length} of ${filtered.length})'))))),
      const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(16), child: Center(child: Text('Series data and posters: TVmaze • CC BY-SA')))),
      const SliverToBoxAdapter(child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24), child: ContactFooter())),
    ]));
  }
}
