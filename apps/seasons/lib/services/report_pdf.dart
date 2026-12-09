import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/diary.dart';
import '../time/hk_calendar.dart';

class PhonePdf {
  const PhonePdf({required this.file, required this.shared});

  final File file;
  final bool shared;
}

Future<PhonePdf> writeAndShareReport({
  required String patientName,
  required String clinicName,
  required List<DateTime> days,
  required Map<String, CheckIn> checkIns,
}) async {
  final bytes = await buildReportPdf(
    patientName: patientName,
    clinicName: clinicName,
    days: days,
    checkIns: checkIns,
  );
  final directory = await getApplicationDocumentsDirectory();
  final start = isoDate(days.first);
  final end = isoDate(days.last);
  final file = File('${directory.path}/seasons-amber-health-$start-to-$end.pdf');
  await file.writeAsBytes(bytes, flush: true);
  var shared = false;
  try {
    final result = await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'Seasons symptom summary',
    );
    shared = result.status != ShareResultStatus.unavailable;
  } catch (_) {
    shared = false;
  }
  return PhonePdf(file: file, shared: shared);
}

Future<Uint8List> buildReportPdf({
  required String patientName,
  required String clinicName,
  required List<DateTime> days,
  required Map<String, CheckIn> checkIns,
}) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Inter-Regular.ttf'));
  final semibold = pw.Font.ttf(await rootBundle.load('assets/fonts/Inter-SemiBold.ttf'));
  final serif = pw.Font.ttf(
    await rootBundle.load('assets/fonts/DMSerifDisplay-Regular.ttf'),
  );
  final plum = PdfColor.fromInt(0xFF38263D);
  final muted = PdfColor.fromInt(0xFF6D5B6E);
  final logged = [
    for (final day in days)
      if (checkIns[isoDate(day)] != null) day,
  ];

  final document = pw.Document();
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        pw.Text(
          'Seasons',
          style: pw.TextStyle(font: serif, fontSize: 28, color: plum),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Symptom summary',
          style: pw.TextStyle(font: serif, fontSize: 22, color: plum),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          reportAlreadyShared(clinicName),
          style: pw.TextStyle(font: regular, fontSize: 11, color: muted),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          symptomDisclaimer,
          style: pw.TextStyle(font: regular, fontSize: 11, color: muted),
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          '$patientName · ${logged.length} of ${days.length} days logged',
          style: pw.TextStyle(font: regular, fontSize: 12, color: plum),
        ),
        pw.Text(
          rangeLabel(days.first, days.last),
          style: pw.TextStyle(font: regular, fontSize: 12, color: muted),
        ),
        pw.SizedBox(height: 16),
        for (final symptom in Symptom.values) ...[
          pw.Text(
            symptom.label,
            style: pw.TextStyle(font: semibold, fontSize: 13, color: plum),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            days
                .map((day) {
                  final row = checkIns[isoDate(day)];
                  final mark = row == null ? '—' : row.scores[symptom]!.label;
                  return '${day.day} $mark';
                })
                .join('   '),
            style: pw.TextStyle(font: regular, fontSize: 10, color: plum),
          ),
          pw.SizedBox(height: 10),
        ],
        pw.SizedBox(height: 6),
        pw.Text(
          'Notes',
          style: pw.TextStyle(font: serif, fontSize: 18, color: plum),
        ),
        pw.SizedBox(height: 6),
        if (logged.isEmpty)
          pw.Text(
            'No notes in this window.',
            style: pw.TextStyle(font: regular, fontSize: 11, color: muted),
          )
        else
          for (final day in logged)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(
                '${longDate(day)} — ${checkIns[isoDate(day)]!.note ?? 'No note'}',
                style: pw.TextStyle(font: regular, fontSize: 11, color: plum),
              ),
            ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Generated on this phone. Nothing was uploaded.',
          style: pw.TextStyle(font: regular, fontSize: 10, color: muted),
        ),
      ],
    ),
  );
  return document.save();
}
