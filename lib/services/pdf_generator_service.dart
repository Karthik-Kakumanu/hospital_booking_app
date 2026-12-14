import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/video_e_prescription_model.dart';

Future<Uint8List> generateEPrescriptionPdf(
  VideoEPrescriptionModel model,
) async {
  final doc = pw.Document();

  final logoData = await rootBundle.load('assets/images/icon.png');
  final logo = pw.MemoryImage(logoData.buffer.asUint8List());
  final createdAt = model.createdAt?.toDate();
  final dateLabel = createdAt == null
      ? DateTime.now().toIso8601String().split('T').first
      : createdAt.toIso8601String().split('T').first;

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) {
        final medications =
            model.medications.where((m) => m.name.isNotEmpty).toList();
        final diagnosisText =
            model.diagnosis.trim().isEmpty ? 'Not provided' : model.diagnosis;
        final adviceText = model.advice.trim().isEmpty ? 'None' : model.advice;

        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    pw.Image(logo, width: 48, height: 48),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      'MediKonn',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#1B5E20'),
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'E-Prescription',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text('Date: $dateLabel'),
                  ],
                ),
              ],
            ),
            pw.Divider(height: 24, color: PdfColor.fromHex('#A5D6A7')),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColor.fromHex('#A5D6A7')),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Patient: ${model.patientName.isEmpty ? 'Patient' : model.patientName}',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                      'Patient ID: ${model.patientId.isEmpty ? 'N/A' : model.patientId}'),
                  pw.Text(
                      'Appointment ID: ${model.appointmentId.isEmpty ? 'N/A' : model.appointmentId}'),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Diagnosis:',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(diagnosisText),
            pw.SizedBox(height: 12),
            pw.Text(
              'Rx',
              style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              context: context,
              headers: ['Name', 'Dosage', 'Duration'],
              data: medications.isEmpty
                  ? [
                      ['No medications listed.', '', '']
                    ]
                  : medications
                      .map((m) => [m.name, m.dosage, m.duration])
                      .toList(),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'General Advice:',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(adviceText),
            pw.Spacer(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text(
                  'Doctor Signature',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );

  return doc.save();
}
