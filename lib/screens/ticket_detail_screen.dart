import '../services/pdf_export_service.dart';
import '../widgets/pdf_action_button.dart';
import '../widgets/contact_footer.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/booking.dart';
import '../providers/planner_provider.dart';

class TicketDetailScreen extends StatelessWidget {
  const TicketDetailScreen({super.key, required this.booking, this.confirmed = false});
  final Booking booking;
  final bool confirmed;

  Future<void> _cancel(BuildContext context) async {
    final provider = context.read<PlannerProvider>();
    final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Cancel reservation?'),
      content: const Text('Your seats will become available again.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep ticket')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cancel')),
      ],
    ));
    if (yes != true || !context.mounted) return;
    final removed = await provider.cancel(booking.id);
    if (!context.mounted) return;
    if (removed) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.storageError ?? 'Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final active = planner.bookings.any((b) => b.id == booking.id);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(appBar: AppBar(title: Text(confirmed ? 'Reservation confirmed' : 'Electronic ticket')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
        Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 540), child: Card(
          clipBehavior: Clip.antiAlias, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(padding: const EdgeInsets.all(24), decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF4439A2), Color(0xFF252943)])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.confirmation_number_outlined, color: Colors.white, size: 42),
                const SizedBox(height: 14),
                const Text('CINETRACK  /  DEMO TICKET', style: TextStyle(color: Color(0xFFB7A9FF), letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text(booking.title, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(active ? 'Reservation confirmed' : 'Reservation cancelled', style: const TextStyle(color: Colors.white70)),
              ])),
            Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _field(context, 'CINEMA', booking.cinema),
              const SizedBox(height: 16),
              Wrap(spacing: 28, runSpacing: 12, children: [
                _field(context, 'DATE', booking.date.isEmpty ? 'Legacy reservation' : booking.date),
                _field(context, 'TIME', booking.time),
                _field(context, 'GUEST', booking.customer),
              ]),
              const Divider(height: 32),
              _field(context, 'YOUR SEATS', booking.seats.join(', ')),
              const SizedBox(height: 16),
              _field(context, 'TOTAL', '${booking.total.toStringAsFixed(0)} ₸'),
              const Divider(height: 32),
              if (active) Center(child: Container(
                padding: const EdgeInsets.all(8), color: Colors.white,
                child: QrImageView(data: 'CINETRACK-DEMO:${booking.id}', size: 132,
                  version: QrVersions.auto, backgroundColor: Colors.white),
              )) else Icon(Icons.cancel_outlined, size: 44, color: colors.error),
              const SizedBox(height: 8),
              Text(booking.id, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Local student demo • not valid for cinema admission', textAlign: TextAlign.center),
            ])),
          ]),
        ))),
        const SizedBox(height: 18),
        Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 540),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            PdfActionButton(label: 'Download ticket (PDF)', onSave: () async =>
              PdfExportService.save(await PdfExportService.ticket(booking, active: active), 'CINETRACK-${booking.id}')),
            const SizedBox(height: 10),
            WhatsAppButton(message: 'Hello CINETRACK! I have a question about demo reservation ${booking.id}.',
              label: 'Ask about this ticket'),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
          ]))),

        if (active) TextButton.icon(onPressed: planner.bookingBusy ? null : () => _cancel(context),
          icon: const Icon(Icons.cancel_outlined), label: const Text('Cancel reservation')),
        const SizedBox(height: 20), const ContactFooter(),
      ])),
    );
  }
  Widget _field(BuildContext context, String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, letterSpacing: 1.3, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 4), Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
    ]);
}
