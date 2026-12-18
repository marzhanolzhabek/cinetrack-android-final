import 'package:flutter/material.dart';

class StatePanel extends StatelessWidget {
  const StatePanel({super.key, required this.message, this.retry, this.icon = Icons.movie_filter_outlined});
  final String message;
  final VoidCallback? retry;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 48), const SizedBox(height: 12), Text(message, textAlign: TextAlign.center), if (retry != null) ...[const SizedBox(height: 12), FilledButton(onPressed: retry, child: const Text('Retry'))]])));
}
