import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinetrack_final/models/show.dart';
import 'package:cinetrack_final/providers/planner_provider.dart';
import 'package:cinetrack_final/screens/booking_screen.dart';
import 'package:cinetrack_final/services/storage_service.dart';

void main() {
  testWidgets('Screening form fits small and large screen widths', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final planner = PlannerProvider(storage);
    final show = Show.fromJson({'id': 1, 'name': 'Demo show with a long title'});
    addTearDown(() async { await tester.binding.setSurfaceSize(null); planner.dispose(); });
    for (final size in [const Size(320, 640), const Size(800, 1000)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(ChangeNotifierProvider.value(value: planner, child:
        MaterialApp(home: BookingScreen(show: show))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
