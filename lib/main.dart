import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/catalog_provider.dart';
import 'providers/planner_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/detail_screen.dart';
import 'screens/shell_screen.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'widgets/brand_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final links = kIsWeb ? null : AppLinks();
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final theme = ThemeProvider(storage);
  final planner = PlannerProvider(storage);
  final catalog = CatalogProvider(const ApiService(), storage);
  runApp(MultiProvider(providers: [ChangeNotifierProvider(create: (_) => theme), ChangeNotifierProvider(create: (_) => planner), ChangeNotifierProvider(create: (_) => catalog..load())], child: CineApp(links: links)));
}
class CineApp extends StatefulWidget {
  const CineApp({super.key, this.links});
  final AppLinks? links;
  @override
  State<CineApp> createState() => _CineAppState();
}
class _CineAppState extends State<CineApp> {
  final _navigator = GlobalKey<NavigatorState>();
  StreamSubscription<Uri>? _subscription;
  String? _lastLink;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || widget.links == null) return;
      _subscription = widget.links!.uriLinkStream.listen(_handle, onError: (Object _) {});
      try {
        final initial = await widget.links!.getInitialLink();
        if (mounted && initial != null) await _handle(initial);
      } catch (_) { /* A missing or unsupported initial link is not fatal. */ }
    });
  }
  Future<void> _handle(Uri uri) async {
    if (uri.scheme != 'narxoz' || uri.host != 'cinema' || uri.pathSegments.length != 2 || uri.pathSegments.first != 'show') { return; }
    final id = int.tryParse(uri.pathSegments.last);
    if (id == null || _lastLink == uri.toString()) { return; }
    _lastLink = uri.toString();
    try { final show = await context.read<CatalogProvider>().byId(id); if (mounted) { await _navigator.currentState?.push(MaterialPageRoute(builder: (_) => DetailScreen(show: show))); } }
    catch (_) { if (mounted) { final navContext = _navigator.currentContext; if (navContext != null) { ScaffoldMessenger.maybeOf(navContext)?.showSnackBar(const SnackBar(content: Text('Could not open series link.'))); } } }
    finally { _lastLink = null; }
  }
  @override
  void dispose() { _subscription?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => MaterialApp(navigatorKey: _navigator, title: 'CINETRACK', debugShowCheckedModeBanner: false, theme: cineTheme(Brightness.light), darkTheme: cineTheme(Brightness.dark), themeMode: context.watch<ThemeProvider>().mode, home: const ShellScreen());
}
