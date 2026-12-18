import '../widgets/contact_footer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/planner_provider.dart';
import '../services/private_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  final _note = TextEditingController();
  final _storage = const PrivateStorage();
  bool _busy = true;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try { final note = await _storage.read(); if (mounted) { _note.text = note; } }
    catch (_) { if (mounted) { _error = 'Secure storage unavailable on this device.'; } }
    finally { if (mounted) { setState(() => _busy = false); } }
  }
  Future<void> _save() async {
    setState(() => _busy = true);
    try { await _storage.save(_note.text); if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Private diary saved.'))); } }
    catch (_) { if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Secure storage save failed.'))); } }
    finally { if (mounted) { setState(() => _busy = false); } }
  }
  @override
  void dispose() { _note.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    return ListView(padding: const EdgeInsets.all(16), children: [Text('Cinema club', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 12), Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4439A2), Color(0xFF252943)]), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.local_movies, color: Colors.white, size: 38), const SizedBox(height: 10), Text(planner.watchedCount >= 10 ? 'BINGE MASTER' : 'CINEMA EXPLORER', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)), const SizedBox(height: 8), Text('${planner.watchedCount} episodes completed • Goal: 10', style: const TextStyle(color: Colors.white70)), const SizedBox(height: 12), LinearProgressIndicator(value: (planner.watchedCount / 10).clamp(0.0, 1.0).toDouble(), color: Colors.white)])), const SizedBox(height: 12), Card(child: SwitchListTile(title: const Text('Dark mode'), subtitle: const Text('Remember appearance after restart'), value: context.watch<ThemeProvider>().dark, onChanged: (v) async {
      try { await context.read<ThemeProvider>().setDark(v); }
      catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save theme'))); }
    })), const SizedBox(height: 18), Text('Private cinema diary', style: Theme.of(context).textTheme.titleLarge), const Text('Encrypted storage on supported Android devices.'), const SizedBox(height: 10), if (_error != null) Text(_error!), TextField(controller: _note, enabled: !_busy && _error == null, maxLines: 5, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Write your thoughts about a series...')), const SizedBox(height: 10), FilledButton.icon(onPressed: _busy || _error != null ? null : _save, icon: const Icon(Icons.lock_outline), label: const Text('Save private diary')), const SizedBox(height: 24), const Text('CINETRACK • Student demo\nSeries information and images supplied by TVmaze (CC BY-SA).\nhttps://www.tvmaze.com/api'), const SizedBox(height: 16), const ContactFooter()]);
  }
}
