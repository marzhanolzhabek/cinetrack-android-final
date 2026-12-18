import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/booking.dart';
import '../models/show.dart';
import '../providers/planner_provider.dart';
import 'ticket_detail_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.show});
  final Show show;
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _selected = <String>{};
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String _cinema = 'CineTrack Central', _time = '18:30';
  DateTime _date = DateTime.now();
  static const _cinemas = {
    'CineTrack Central': 1800.0, 'CineTrack Studio': 2200.0, 'CineTrack Premium': 2800.0,
  };
  static const _times = ['12:00', '15:00', '18:30', '21:00'];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void dispose() { _name.dispose(); super.dispose(); }
  String _isoDate(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  String get _dateKey => _isoDate(_date);
  double get _price => _cinemas[_cinema]!;
  void _chooseSession(VoidCallback action) => setState(() { action(); _selected.clear(); });

  Future<void> _confirm() async {
    if (!_form.currentState!.validate() || _selected.isEmpty) return;
    final planner = context.read<PlannerProvider>();
    final booking = Booking(id: 'CT-${DateTime.now().microsecondsSinceEpoch}',
      title: widget.show.title, showId: widget.show.id, cinema: _cinema, date: _dateKey,
      seats: _selected.toList()..sort(), time: _time, price: _price, customer: _name.text.trim());
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm demo reservation'),
      content: Text('${booking.title}\n${booking.cinema}\n${booking.date} · ${booking.time}\nSeats: ${booking.seats.join(', ')}\nTotal: ${booking.total.toStringAsFixed(0)} ₸\n\nNo real payment will be taken.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
      ],
    ));
    if (confirm != true || !mounted) return;
    final saved = await planner.book(booking);
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(planner.storageError ?? 'Some seats are no longer available. Select again.')));
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => TicketDetailScreen(booking: booking, confirmed: true)));
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final colors = Theme.of(context).colorScheme;
    final reserved = planner.reservedSeats(showId: widget.show.id, title: widget.show.title,
      cinema: _cinema, date: _dateKey, time: _time);
    final days = List.generate(7, (i) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day + i);
    });
    final validSelection = _selected.isNotEmpty && !_selected.any(reserved.contains);
    return Scaffold(
      appBar: AppBar(title: const Text('Screening planner')),
      body: SafeArea(child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF4439A2), Color(0xFF252943)]),
              borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SCREENING PLANNER', style: TextStyle(color: Color(0xFFB7A9FF), fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(widget.show.title, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Fictional screenings and venues · demo only', style: TextStyle(color: Colors.white70)),
              ])),
            const SizedBox(height: 22),
            Text('Cinema', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: _cinemas.keys.map((c) =>
              ChoiceChip(label: Text(c), selected: _cinema == c, onSelected: (_) => _chooseSession(() => _cinema = c))).toList()),
            const SizedBox(height: 20),
            Text('Date', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: days.map((day) => ChoiceChip(
              label: Text('${_weekdays[day.weekday - 1]} ${day.day}/${day.month}'),
              selected: _isoDate(day) == _dateKey, onSelected: (_) => _chooseSession(() => _date = day))).toList()),
            const SizedBox(height: 20),
            Text('Session', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: _times.map((t) => ChoiceChip(
              label: Text(t), selected: _time == t, onSelected: (_) => _chooseSession(() => _time = t))).toList()),
            const SizedBox(height: 24),
            Text('Choose your seats', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(
              color: colors.primaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Text('S C R E E N', textAlign: TextAlign.center, style: TextStyle(color: colors.onPrimaryContainer))),
            const SizedBox(height: 22),
            GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: 30,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, crossAxisSpacing: 5, mainAxisSpacing: 5),
              itemBuilder: (context, i) {
                final seat = '${String.fromCharCode(65 + i ~/ 6)}${i % 6 + 1}';
                final blocked = reserved.contains(seat) || i == 8 || i == 9;
                final chosen = _selected.contains(seat);
                return Material(
                  color: blocked ? colors.surfaceContainerHighest : chosen ? colors.primary : colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(borderRadius: BorderRadius.circular(9), onTap: blocked || planner.bookingBusy ? null : () =>
                    setState(() { if (!_selected.add(seat)) _selected.remove(seat); }),
                    child: Center(child: Text(seat, style: TextStyle(fontSize: 12,
                      color: blocked ? colors.onSurfaceVariant : chosen ? colors.onPrimary : colors.onSecondaryContainer)))),
                );
              }),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 8, children: [
              _legend(colors.secondaryContainer, 'Available'), _legend(colors.primary, 'Selected'),
              _legend(colors.surfaceContainerHighest, 'Unavailable'),
            ]),
            const SizedBox(height: 20),
            TextFormField(controller: _name, decoration: const InputDecoration(
              labelText: 'Demo guest name', hintText: 'Guest', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty ? 'Enter a demo name' : null),
            const SizedBox(height: 18),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Reservation summary', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8), Text('$_cinema · $_dateKey · $_time'),
                Text('Selected: ${_selected.isEmpty ? 'None' : (_selected.toList()..sort()).join(', ')}'),
                Text('${_price.toStringAsFixed(0)} ₸ per seat'),
                const Divider(),
                Text('Total: ${(_selected.length * _price).toStringAsFixed(0)} ₸', style: Theme.of(context).textTheme.titleLarge),
              ]))),
            if (planner.storageError != null) Text(planner.storageError!, style: TextStyle(color: colors.error)),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: !validSelection || planner.bookingBusy ? null : _confirm,
              icon: const Icon(Icons.confirmation_number_outlined), label: Text(planner.bookingBusy ? 'Saving…' : 'Confirm reservation')),
            const SizedBox(height: 18),
          ],
        ))),
      ]))),
    );
  }
  Widget _legend(Color color, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
    const SizedBox(width: 6), Text(label, style: const TextStyle(fontSize: 12)),
  ]);
}
