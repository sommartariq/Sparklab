import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show Uint8List, rootBundle;

class LedgerPDFGenerator {
  static Future<pw.Document> generateSingleLedgerPDF(Map<String, dynamic> log,
      {List<Map<String, dynamic>>? ledgerEntries,
      double openingBalance = 0.0}) async {
    final pdf = pw.Document();

    // Load logo image from assets as Uint8List (with error handling)
    Uint8List? logoBytes;
    try {
      logoBytes = await rootBundle
          .load('assets/logo/mills.png')
          .then((data) => data.buffer.asUint8List());
    } catch (e) {
      print("Failed to load logo: $e");
      // Continue without logo
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header with logo
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (logoBytes != null)
                      pw.Container(
                        height: 60,
                        width: 120,
                        child: pw.Image(pw.MemoryImage(logoBytes)),
                      ),
                    pw.Spacer(),
                    pw.Text(
                      'Supply Log Ledger',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 30),

                // Vendor Description
                pw.Text(
                  'Vendor: ${log['vendor_description'] ?? ''}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                // Month of the ledger
                pw.Text(
                  'Month: ${_getMonthYear(log['date'] ?? '')}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                // Location
                pw.Text(
                  'Location: ${log['location_description'] ?? ''}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 20),

                // Opening Balance
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                    color: PdfColors.grey100,
                  ),
                  child: pw.Text(
                    'Opening Balance: Rs ${openingBalance.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                pw.SizedBox(height: 20),

                // Ledger Table
                _buildLedgerTable(ledgerEntries ?? [log], openingBalance),
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildLedgerTable(
      List<Map<String, dynamic>> entries, double openingBalance) {
    double runningBalance = openingBalance;

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 1),
      columnWidths: {
        0: const pw.FixedColumnWidth(60), // Date
        1: const pw.FixedColumnWidth(70), // Supply ID
        2: const pw.FixedColumnWidth(80), // Supply Location
        3: const pw.FixedColumnWidth(70), // Invoice Number
        4: const pw.FixedColumnWidth(50), // Quantity
        5: const pw.FixedColumnWidth(60), // Vendor ID
        6: const pw.FixedColumnWidth(60), // Fuel Type
        7: const pw.FixedColumnWidth(45), // Rate
        8: const pw.FixedColumnWidth(60), // Value Excl GST
        9: const pw.FixedColumnWidth(35), // GST%
        10: const pw.FixedColumnWidth(50), // GST Amount
        11: const pw.FixedColumnWidth(60), // Debit Amount
        12: const pw.FixedColumnWidth(60), // Credit Amount
        13: const pw.FixedColumnWidth(60), // Balance
      },
      children: [
        // Header Row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('Date', isHeader: true),
            _buildTableCell('Supply ID', isHeader: true),
            _buildTableCell('Supply Location', isHeader: true),
            _buildTableCell('Invoice Number', isHeader: true),
            _buildTableCell('Quantity', isHeader: true),
            _buildTableCell('Vendor ID', isHeader: true),
            _buildTableCell('Fuel Type', isHeader: true),
            _buildTableCell('Rate', isHeader: true),
            _buildTableCell('Value Excl GST', isHeader: true),
            _buildTableCell('GST%', isHeader: true),
            _buildTableCell('GST Amount', isHeader: true),
            _buildTableCell('Debit Amount', isHeader: true),
            _buildTableCell('Credit Amount', isHeader: true),
            _buildTableCell('Balance', isHeader: true),
          ],
        ),

        // Data Rows
        ...entries.map((entry) {
          double gstAmount = _calculateGSTAmount(entry);
          double debitAmount = _toDouble(entry['totalValue']);
          double creditAmount = _toDouble(entry['payment_amount']);
          runningBalance = runningBalance + debitAmount - creditAmount;

          return pw.TableRow(
            children: [
              _buildTableCell(_formatDate(entry['date'] ?? '')),
              _buildTableCell(entry['supply_id']?.toString() ?? ''),
              _buildTableCell(entry['supply_location'] ??
                  entry['location_description'] ??
                  ''),
              _buildTableCell(entry['invoicenumber']?.toString() ?? ''),
              _buildTableCell(entry['quantity']?.toString() ?? ''),
              _buildTableCell(entry['vendor_id']?.toString() ?? ''),
              _buildTableCell(entry['fueltype_description'] ?? ''),
              _buildTableCell(entry['fuel_rate']?.toString() ?? ''),
              _buildTableCell((entry['value'] ?? 0).toString()),
              _buildTableCell('${entry['gst'] ?? 0}%'),
              _buildTableCell(gstAmount.toStringAsFixed(2)),
              _buildTableCell(debitAmount.toStringAsFixed(2)),
              _buildTableCell(creditAmount.toStringAsFixed(2)),
              _buildTableCell(runningBalance.toStringAsFixed(2)),
            ],
          );
        }).toList(),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 8 : 7,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static double _calculateGSTAmount(Map<String, dynamic> entry) {
    double value = _toDouble(entry['value']);
    double gstPercent = _toDouble(entry['gst']);

    return (value * gstPercent) / 100;
  }

  static String _formatDate(String isoDate) {
    try {
      final DateTime parsedDate = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yy').format(parsedDate);
    } catch (_) {
      return isoDate;
    }
  }

  static String _getMonthYear(String isoDate) {
    try {
      final DateTime parsedDate = DateTime.parse(isoDate);
      return DateFormat('MMMM yyyy').format(parsedDate);
    } catch (_) {
      return '';
    }
  }

  // Method to generate ledger for multiple entries (e.g., for a whole month)
  static Future<pw.Document> generateMonthlyLedgerPDF(
      List<Map<String, dynamic>> entries,
      String vendorDescription,
      String locationDescription,
      String month,
      {double openingBalance = 0.0}) async {
    final pdf = pw.Document();

    // Load logo image from assets as Uint8List
    final Uint8List logoBytes = await rootBundle
        .load('assets/logo/mills.png')
        .then((data) => data.buffer.asUint8List());
    final pw.ImageProvider logoImage = pw.MemoryImage(logoBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header with logo
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (logoBytes != null)
                      pw.Container(
                        height: 60,
                        width: 120,
                        child: pw.Image(logoImage),
                      ),
                    pw.Spacer(),
                    pw.Text(
                      'Monthly Supply Ledger',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 30),

                // Vendor Description
                pw.Text(
                  'Vendor: $vendorDescription',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                // Month of the ledger
                pw.Text(
                  'Month: $month',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                // Location
                pw.Text(
                  'Location: $locationDescription',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 20),

                // Opening Balance
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                    color: PdfColors.grey100,
                  ),
                  child: pw.Text(
                    'Opening Balance: Rs ${openingBalance.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                pw.SizedBox(height: 20),

                // Ledger Table
                _buildLedgerTable(entries, openingBalance),
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }
}
