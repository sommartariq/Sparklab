import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';

class PdfGeneratorService {
  static Future<void> generateAndDownloadInvoice(
      Map<String, dynamic> supplyLog) async {
    try {
      if (Platform.isAndroid) {
        if (await Permission.manageExternalStorage.isGranted) {
          // permission granted
        } else {
          // Request manage all files access permission on Android 11+
          final status = await Permission.manageExternalStorage.request();
          if (!status.isGranted) {
            throw Exception('Manage External Storage permission denied');
          }
        }
      }

      // Create PDF document
      final pdf = pw.Document();

      // Load company logo (optional)
      Uint8List? logoBytes;
      try {
        final ByteData data = await rootBundle.load('assets/logo/mills.png');
        logoBytes = data.buffer.asUint8List();
      } catch (e) {
        // Logo loading failed, continue without logo
      }

      // Add page to PDF
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header section
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (logoBytes != null)
                          pw.Container(
                            height: 60,
                            width: 120,
                            child: pw.Image(pw.MemoryImage(logoBytes)),
                          ),
                        pw.SizedBox(height: 10),
                        pw.Text(
                          'Vendor Wise Invoice',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Invoice Date: ${_formatDate(DateTime.now().toString())}',
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                        pw.Text(
                          'Supply Date: ${_formatDate(supplyLog['date'] ?? '')}',
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 30),

                // Vendor Information
                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Vendor Information',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                          'Vendor: ${supplyLog['vendor_description'] ?? 'N/A'}'),
                      pw.Text(
                          'Location: ${supplyLog['location_description'] ?? 'N/A'}'),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),

                // Supply Details Table
                pw.Text(
                  'Supply Details',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),

                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    // Header row
                    pw.TableRow(
                      decoration:
                          const pw.BoxDecoration(color: PdfColors.grey100),
                      children: [
                        _buildTableCell('Description', isHeader: true),
                        _buildTableCell('Details', isHeader: true),
                      ],
                    ),
                    // Data rows
                    pw.TableRow(children: [
                      _buildTableCell('Invocie Number'),
                      _buildTableCell(
                          supplyLog['invoicenumber']?.toString() ?? 'N/A'),
                    ]),
                    pw.TableRow(children: [
                      _buildTableCell('Quantity'),
                      _buildTableCell(
                          '${supplyLog['quantity']?.toString() ?? 'N/A'} kg'),
                    ]),
                    pw.TableRow(children: [
                      _buildTableCell('Fuel Type'),
                      _buildTableCell(
                          supplyLog['fueltype_description']?.toString() ??
                              'N/A'),
                    ]),
                    pw.TableRow(children: [
                      _buildTableCell('Fuel Rate'),
                      // ignore: unnecessary_string_interpolations
                      _buildTableCell(
                          '${supplyLog['fuel_rate']?.toString() ?? 'N/A'}'),
                    ]),

                    pw.TableRow(children: [
                      _buildTableCell('Value (exludes gst)'),
                      _buildTableCell(_formatDate(supplyLog['value'] ?? '')),
                    ]),

                    pw.TableRow(children: [
                      _buildTableCell('GST %'),
                      _buildTableCell(_formatDate(supplyLog['gst'] ?? '')),
                    ]),

                    pw.TableRow(children: [
                      _buildTableCell('Total Value (includes gst)'),
                      _buildTableCell(
                          _formatDate(supplyLog['totalValue'] ?? '')),
                    ]),
                  ],
                ),

                pw.SizedBox(height: 30),

                // Footer
                pw.Spacer(),
                pw.Container(
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    'This is a computer-generated invoice.',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontStyle: pw.FontStyle.italic,
                      color: PdfColors.grey600,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save PDF to device
      await _savePdfToDevice(pdf, supplyLog);
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: isHeader ? 12 : 11,
        ),
      ),
    );
  }

  static String _formatDate(String isoDate) {
    try {
      final DateTime parsedDate = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (_) {
      return isoDate;
    }
  }

  static Future<void> _savePdfToDevice(
      pw.Document pdf, Map<String, dynamic> supplyLog) async {
    try {
      final Uint8List bytes = await pdf.save();

      // Generate filename
      String fileName =
          'Invoice_${supplyLog['vendor_description']?.toString().replaceAll(' ', '_') ?? 'Unknown'}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      if (Platform.isAndroid) {
        // For Android, save to Downloads folder
        final Directory? downloadsDir = await getExternalStorageDirectory();
        if (downloadsDir != null) {
          final String downloadsPath = '/storage/emulated/0/Download';
          final Directory downloadDir = Directory(downloadsPath);

          if (await downloadDir.exists()) {
            final File file = File('${downloadDir.path}/$fileName');
            await file.writeAsBytes(bytes);

            // Open the PDF file
            await OpenFile.open(file.path);
          } else {
            // Fallback to app directory
            final File file = File('${downloadsDir.path}/$fileName');
            await file.writeAsBytes(bytes);
            await OpenFile.open(file.path);
          }
        }
      } else if (Platform.isIOS) {
        // For iOS, save to app documents directory
        final Directory appDocDir = await getApplicationDocumentsDirectory();
        final File file = File('${appDocDir.path}/$fileName');
        await file.writeAsBytes(bytes);

        // Open the PDF file
        await OpenFile.open(file.path);
      }
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }
}
