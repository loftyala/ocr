import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';

class PdfService {
  /// Generates a PDF with extracted form data and raw OCR text
  /// 
  /// [extractedData] - Map containing parsed form fields
  /// [rawOcrText] - The original OCR text
  /// [imagePath] - Optional path to the original image to include in PDF
  /// Returns the path to the generated PDF file
  static Future<String?> generatePdf({
    required Map<String, String> extractedData,
    required String rawOcrText,
    String? imagePath,
  }) async {
    try {
      final pdf = pw.Document();

      // Load image if provided
      pw.ImageProvider? imageProvider;
      if (imagePath != null && imagePath.isNotEmpty) {
        final imageFile = File(imagePath);
        if (await imageFile.exists()) {
          final imageBytes = await imageFile.readAsBytes();
          imageProvider = pw.MemoryImage(imageBytes);
        }
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Extracted Form Data',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),
              
              pw.SizedBox(height: 20),

              // Include image if available
              if (imageProvider != null) ...[
                pw.Text(
                  'Original Image:',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  height: 200,
                  child: pw.Image(imageProvider, fit: pw.BoxFit.contain),
                ),
                pw.SizedBox(height: 20),
              ],

              // Extracted Fields Section
              pw.Text(
                'Extracted Information:',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              
              pw.SizedBox(height: 15),

              // Create a table for the extracted data
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                columnWidths: {
                  0: const pw.FixedColumnWidth(100),
                  1: const pw.FlexColumnWidth(),
                },
                children: [
                  _buildTableRow('Name:', extractedData['name'] ?? 'Not found'),
                  _buildTableRow('Email:', extractedData['email'] ?? 'Not found'),
                  _buildTableRow('Phone:', extractedData['phone'] ?? 'Not found'),
                  _buildTableRow('Date:', extractedData['date'] ?? 'Not found'),
                  _buildTableRow('ID Number:', extractedData['id'] ?? 'Not found'),
                ],
              ),

              pw.SizedBox(height: 30),

              // Raw OCR Text Section
              pw.Text(
                'Raw OCR Text:',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              
              pw.SizedBox(height: 15),

              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(8),
                  color: PdfColors.grey100,
                ),
                child: pw.Text(
                  rawOcrText.isNotEmpty ? rawOcrText : 'No text extracted',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    lineSpacing: 1.5,
                  ),
                ),
              ),

              // Footer with timestamp
              pw.SizedBox(height: 30),
              pw.Divider(),
              pw.Text(
                'Generated on: ${DateTime.now().toString()}',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ];
          },
        ),
      );

      // Save the PDF
      final output = await getApplicationDocumentsDirectory();
      final fileName = 'extracted_form_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      return file.path;
    } catch (e) {
      print('Error generating PDF: $e');
      return null;
    }
  }

  /// Helper method to build table rows
  static pw.TableRow _buildTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  /// Shares the generated PDF file
  static Future<void> sharePdf(String filePath) async {
    try {
      await Share.shareXFiles([XFile(filePath)], text: 'Extracted Form Data');
    } catch (e) {
      print('Error sharing PDF: $e');
    }
  }

  /// Prints the PDF
  static Future<void> printPdf(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => bytes);
    } catch (e) {
      print('Error printing PDF: $e');
    }
  }

  /// Gets the documents directory path for saving files
  static Future<String> getDocumentsPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }
}
