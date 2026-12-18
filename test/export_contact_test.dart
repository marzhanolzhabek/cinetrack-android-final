import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cinetrack_final/services/contact_service.dart';
import 'package:cinetrack_final/services/pdf_export_service.dart';
import 'package:cinetrack_final/widgets/contact_footer.dart';
import 'package:cinetrack_final/models/booking.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Export generates a real PDF document locally', () async {
    final booking = Booking(id: 'CT-123', title: 'Demo series', seats: ['A1','A2'],
      time: '18:30', price: 1800, date: '2026-12-18');
    final bytes = await PdfExportService.ticket(booking, active: true);
    final cancelled = await PdfExportService.ticket(booking, active: false);
    expect(String.fromCharCodes(cancelled.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('WhatsApp URL is valid, with encoded message and configured number', () {
    final uri = ContactService.whatsappUri('Hello & help?');
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/${ContactService.phone}');
    expect(uri.queryParameters['text'], 'Hello & help?');
  });

  testWidgets('Contact footer and FAQ work on small and wide screens', (tester) async {
    addTearDown(() async { await tester.binding.setSurfaceSize(null); });
    for (final size in [const Size(320, 640), const Size(1280, 850)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(const MaterialApp(home: Scaffold(
        body: SingleChildScrollView(padding: EdgeInsets.all(16), child: ContactFooter()),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Write on WhatsApp'), findsOneWidget);
      await tester.ensureVisible(find.text('Help & FAQ'));
      await tester.tap(find.text('Help & FAQ'));
      await tester.pumpAndSettle();
      expect(find.text('Frequently asked questions'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
