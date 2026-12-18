import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/booking.dart';


class PdfExportService {
  static const _accent = PdfColor(0.19, 0.15, 0.36);

  static Future<pw.Document> _document() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/DejaVuSans.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/DejaVuSans-Bold.ttf'));
    return pw.Document(theme: pw.ThemeData.withFont(base: regular, bold: bold));
  }

  static pw.Widget _field(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 12),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
      pw.SizedBox(height: 3),
      pw.Text(value, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    ]),
  );

  static pw.Widget _header(String subtitle) => pw.Container(
    padding: const pw.EdgeInsets.all(22),
    decoration: pw.BoxDecoration(color: _accent, borderRadius: pw.BorderRadius.circular(14)),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text('CINETRACK', style: pw.TextStyle(color: PdfColors.white,
        fontWeight: pw.FontWeight.bold, fontSize: 24)),
      pw.SizedBox(height: 7),
      pw.Text(subtitle, style: const pw.TextStyle(color: PdfColors.white, fontSize: 12)),
    ]),
  );

  static Future<bool> save(Uint8List bytes, String name) async {
    final safeName = name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (kIsWeb) {
      await FileSaver.instance.saveFile(name: safeName, bytes: bytes,
        fileExtension: 'pdf', mimeType: MimeType.pdf);
      return true;
    }
    final path = await FileSaver.instance.saveAs(name: safeName, bytes: bytes,
      fileExtension: 'pdf', mimeType: MimeType.pdf);
    return path != null && path.isNotEmpty;
  }

  static Future<Uint8List> ticket(Booking booking, {required bool active}) async {
    final doc = await _document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(38),
      build: (_) => [
        _header(active ? 'ELECTRONIC TICKET / DEMO' : 'CANCELLED RESERVATION / DEMO'),
        pw.SizedBox(height: 22),
        pw.Text(booking.title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 16),
        _field('CINEMA', booking.cinema),
        _field('DATE AND TIME', '${booking.date.isEmpty ? 'Legacy reservation' : booking.date}  /  ${booking.time}'),
        _field('SEATS', booking.seats.join(', ')),
        _field('TOTAL', '${booking.total.toStringAsFixed(0)} KZT'),
        _field('RESERVATION ID', booking.id),
        pw.Divider(),
        if (active) ...[
          pw.Center(child: pw.BarcodeWidget(barcode: pw.Barcode.qrCode(),
            data: 'CINETRACK-DEMO:${booking.id}', width: 110, height: 110, drawText: false)),
          pw.SizedBox(height: 8),
          pw.Center(child: pw.Text('Demo reference QR only')),
        ],
        pw.SizedBox(height: 16),
        pw.Text('Student demo. Not valid for admission. No real payment was taken.',
          style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 11)),
      ],
    ));
    return doc.save();
  }
}
