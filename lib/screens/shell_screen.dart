import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/planner_provider.dart';
import 'discover_screen.dart';
import 'library_screen.dart';
import 'tickets_screen.dart';
import 'profile_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});
  @override State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  static const _pages = [DiscoverScreen(), LibraryScreen(), TicketsScreen(), ProfileScreen()];

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 1000 &&
        MediaQuery.textScalerOf(context).scale(14) <= 17;
    final planner = context.watch<PlannerProvider>();
    final destinations = [
      const NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
      NavigationDestination(icon: Badge(isLabelVisible: planner.watchlist.isNotEmpty, label: Text('${planner.watchlist.length}'), child: const Icon(Icons.bookmark_outline)), label: 'Watchlist'),
      NavigationDestination(icon: Badge(isLabelVisible: planner.bookings.isNotEmpty, label: Text('${planner.bookings.length}'), child: const Icon(Icons.confirmation_number_outlined)), label: 'Tickets'),
      const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: wide ? 80 : 64,
        titleSpacing: wide ? 24 : 12,
        title: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/brand.png', width: 38, height: 38),
          ),
          const SizedBox(width: 10),
          Flexible(child: Text('CINETRACK', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2))),
        ]),
        actions: [
          if (wide)
            for (var i = 0; i < destinations.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton.icon(
                  onPressed: () => _select(i),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    foregroundColor: _index == i ? colors.primary : colors.onSurfaceVariant,
                    backgroundColor: _index == i ? colors.primary.withAlpha(20) : Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
                  icon: destinations[i].icon,
                  label: Text(destinations[i].label),
                ),
              ),

          SizedBox(width: wide ? 24 : 6),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [colors.surface, colors.primary.withAlpha(10), colors.surface])),
        child: SafeArea(top: false, bottom: false,
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: SizedBox.expand(child: IndexedStack(index: _index, children: [
              for (var i = 0; i < _pages.length; i++)
                HeroMode(enabled: _index == i, child: _pages[i]),
            ])),
          )),
        ),
      ),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: destinations,
      ),
    );
  }
}
