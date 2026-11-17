import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/diagnosis_record.dart';
import '../models/disease_info.dart';

class ReportService {
  /// Generates a PDF Document bytes for a given diagnosis record
  Future<Uint8List> generatePdfReport(DiagnosisRecord record) async {
    final pdf = pw.Document();

    final dateStr = DateFormat('MMMM dd, yyyy • hh:mm a').format(record.timestamp);
    final treatment = DiseaseInfo.defaultTreatments[record.predictionDetail.name] ??
        DiseaseInfo.defaultTreatments[record.predictionDetail.name.replaceAll(' ', '_')] ??
        const TreatmentDetails(
          chemicalTreatment: 'Consult a local agricultural extension specialist for recommended fungicides.',
          organicTreatment: 'Prune infected leaves and maintain good air circulation.',
          dosageInstructions: 'Follow manufacturer label instructions carefully.',
          safetyPrecautions: ['Wear protective gloves and mask when applying treatments.'],
        );

    // Read image if file exists
    pw.ImageProvider? leafImage;
    if (record.imagePath.isNotEmpty) {
      final file = File(record.imagePath);
      if (file.existsSync()) {
        try {
          final imageBytes = await file.readAsBytes();
          leafImage = pw.MemoryImage(imageBytes);
        } catch (_) {}
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header Branding
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 16),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.green800, width: 2),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'TOMATODOC',
                        style: const pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                      pw.Text(
                        'AI Tomato Disease Detection System',
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'DIAGNOSIS REPORT',
                        style: const pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green800,
                        ),
                      ),
                      pw.Text(
                        dateStr,
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Diagnostic Summary Section
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (leafImage != null)
                  pw.Container(
                    width: 140,
                    height: 140,
                    decoration: pw.BoxDecoration(
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.ClipRRect(
                      horizontalRadius: 8,
                      verticalRadius: 8,
                      child: pw.Image(leafImage, fit: pw.BoxFit.cover),
                    ),
                  ),
                if (leafImage != null) pw.SizedBox(width: 20),

                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Detected Disease:',
                        style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
                      ),
                      pw.Text(
                        record.diseaseName,
                        style: const pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red900,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        children: [
                          _buildMetricBox('AI Confidence', '${record.confidence.toStringAsFixed(1)}%'),
                          pw.SizedBox(width: 12),
                          _buildMetricBox('Severity', record.severity.toUpperCase()),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        record.predictionDetail.description,
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Symptoms Section
            if (record.predictionDetail.symptoms.isNotEmpty) ...[
              pw.Text(
                'Identified Symptoms',
                style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
              ),
              pw.SizedBox(height: 6),
              ...record.predictionDetail.symptoms.map(
                (symptom) => pw.Bullet(
                  text: symptom,
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.SizedBox(height: 16),
            ],

            // Treatment Section
            pw.Text(
              'Recommended Treatment Plan',
              style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
            ),
            pw.SizedBox(height: 8),

            _buildSectionCard('Chemical Treatment', treatment.chemicalTreatment),
            pw.SizedBox(height: 8),
            _buildSectionCard('Dosage & Application Instructions', treatment.dosageInstructions),
            pw.SizedBox(height: 8),
            _buildSectionCard('Organic Solution', treatment.organicTreatment),
            pw.SizedBox(height: 16),

            // Safety Precautions
            if (treatment.safetyPrecautions.isNotEmpty) ...[
              pw.Text(
                'Safety Precautions',
                style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red800),
              ),
              pw.SizedBox(height: 6),
              ...treatment.safetyPrecautions.map(
                (precaution) => pw.Bullet(
                  text: precaution,
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
                ),
              ),
            ],

            pw.Spacer(),

            // Footer
            pw.Container(
              padding: const pw.EdgeInsets.only(top: 10),
              decoration: const pw.BoxDecoration(
                border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TomatoDoc AI Diagnosis System • Final Year Project',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                  pw.Text('Report ID: ${record.id}',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildMetricBox(String title, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text(value, style: const pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
        ],
      ),
    );
  }

  pw.Widget _buildSectionCard(String heading, String content) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.green50,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.green200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(heading, style: const pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
          pw.SizedBox(height: 4),
          pw.Text(content, style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey900)),
        ],
      ),
    );
  }

  /// Print or share the generated PDF document
  Future<void> printOrShareReport(DiagnosisRecord record) async {
    final pdfBytes = await generatePdfReport(record);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'TomatoDoc_Report_${record.id}.pdf',
    );
  }
}
