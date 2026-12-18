import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/planner_provider.dart';
import '../widgets/state_panel.dart';
import 'ticket_detail_screen.dart';

class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final tickets = context.watch<PlannerProvider>().bookings;
    if (tickets.isEmpty) return const StatePanel(message: 'No demo reservations yet. Open a series and try Screening demo.', icon: Icons.confirmation_number_outlined);
    return ListView.builder(padding: const EdgeInsets.all(16), itemCount: tickets.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return Padding(padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('My tickets', style: Theme.of(context).textTheme.headlineMedium),
            const Text('Local demo reservations only. Tap a ticket to view or cancel it.'),
          ]));
        final b = tickets[index - 1];
        return Card(child: InkWell(borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TicketDetailScreen(booking: b))),
          child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.confirmation_number_outlined), const SizedBox(width: 10),
              Expanded(child: Text(b.title, style: Theme.of(context).textTheme.titleLarge)),
              const Icon(Icons.chevron_right)]),
            const SizedBox(height: 8), Text(b.cinema),
            if (b.date.isNotEmpty) Text('${b.date} · ${b.time}') else Text(b.time),
            const Divider(),
            Wrap(spacing: 8, runSpacing: 6, children: [
              Chip(label: Text('${b.seats.length} seats')),
              Chip(label: Text('${b.total.toStringAsFixed(0)} ₸')),
            ]),
            const SizedBox(height: 6), const Text('Confirmed · Demo'),
          ]))));
      });
  }
}
