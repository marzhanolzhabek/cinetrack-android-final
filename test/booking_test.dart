import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinetrack_final/models/booking.dart';
import 'package:cinetrack_final/providers/planner_provider.dart';
import 'package:cinetrack_final/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('booking is session-specific, survives reload and cancellation frees seats', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final planner = PlannerProvider(storage);
    Booking ticket(String id, String date, {String cinema = 'CineTrack Central'}) => Booking(
      id: id, title: 'Demo show', showId: 10, seats: ['A1'], time: '18:30',
      cinema: cinema, date: date, price: 1800, customer: 'Demo Guest',
    );
    expect(await planner.book(ticket('x', '2026-12-19')), isTrue);
    expect(await planner.book(ticket('y', '2026-12-19')), isFalse);
    expect(await planner.book(ticket('z', '2026-12-20')), isTrue);
    expect(await planner.book(ticket('a', '2026-12-19', cinema: 'CineTrack Studio')), isTrue);
    final restored = PlannerProvider(storage);
    expect(restored.bookings.length, 3);
    expect(restored.bookings.first.customer, 'Demo Guest');
    expect(await restored.cancel('x'), isTrue);
    expect(await restored.book(ticket('y', '2026-12-19')), isTrue);
    expect(PlannerProvider(storage).bookings.length, 3);
  });
}
