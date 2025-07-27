import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show Uint8List, rootBundle;

class LedgerPDFGenerator {
  static Future<pw.Document> generateSingleLedgerPDF(
    List<Map<String, dynamic>> logs, {
    double openingBalance = 0.0,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    String dateRangeText = '';
    if (fromDate != null && toDate != null) {
      final formatter = DateFormat('dd/MM/yyyy');
      dateRangeText =
          'From: ${formatter.format(fromDate)}   To: ${formatter.format(toDate)}';
    }

    final pdf = pw.Document();

    if (logs.isEmpty) return pdf;

    final log = logs.first;
    final vendorDescription = log['vendor_description'] ?? '';
    final locationDescription = log['location_description'] ?? '';

    Uint8List? logoBytes;
    try {
      logoBytes = await rootBundle
          .load('assets/logo/mills.png')
          .then((data) => data.buffer.asUint8List());
    } catch (e) {
      print("Logo load error: $e");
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
                pw.Row(
                  children: [
                    if (logoBytes != null)
                      pw.Image(pw.MemoryImage(logoBytes),
                          height: 60, width: 120),
                    pw.Spacer(),
                    pw.Text('Vendor Ledger',
                        style: pw.TextStyle(
                            fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 30),
                pw.Text('Vendor: $vendorDescription',
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Text(dateRangeText,
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    )),
                pw.SizedBox(height: 10),
                pw.Text('Location: $locationDescription',
                    style: pw.TextStyle(
                        fontSize: 14, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey),
                        color: PdfColors.grey100,
                      ),
                      child: pw.Text(
                        'Opening Balance: Rs ${_formatNumber(openingBalance)}',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                _buildLedgerTable(logs, openingBalance),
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

    // Calculate totals
    double totalQuantity = 0.0;
    double totalValueExclGst = 0.0;
    double totalGstAmount = 0.0;
    double totalDebitAmount = 0.0;
    double totalCreditAmount = 0.0;

    // Calculate totals first
    for (var entry in entries) {
      double valueExclGst = _toDouble(entry['value']);
      double gstAmount = _toDouble(entry['gstAmount']);
      double debitAmount = _toDouble(entry['totalValue']);
      double creditAmount = _toDouble(entry['paid_amount']);

      totalQuantity += _toDouble(entry['quantity']);
      totalValueExclGst += valueExclGst;
      totalGstAmount += gstAmount;
      totalDebitAmount += debitAmount;
      totalCreditAmount += creditAmount;
    }

    // Final balance should include opening balance
    double finalBalance = openingBalance + totalDebitAmount - totalCreditAmount;

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 1),
      columnWidths: {
        0: const pw.FixedColumnWidth(60), // Date
        1: const pw.FixedColumnWidth(80), // Supply Location
        2: const pw.FixedColumnWidth(70), // Invoice Number
        3: const pw.FixedColumnWidth(50), // Quantity
        4: const pw.FixedColumnWidth(60), // Fuel Type
        5: const pw.FixedColumnWidth(45), // Rate
        6: const pw.FixedColumnWidth(60), // Value Excl GST
        7: const pw.FixedColumnWidth(35), // GST%
        8: const pw.FixedColumnWidth(60), // GST Amount
        9: const pw.FixedColumnWidth(60), // Debit Amount
        10: const pw.FixedColumnWidth(60), // Credit Amount
        11: const pw.FixedColumnWidth(60), // Balance
      },
      children: [
        // Header Row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('Date', isHeader: true),
            _buildTableCell('Supply Location', isHeader: true),
            _buildTableCell('Invoice Number', isHeader: true),
            _buildTableCell('Quantity', isHeader: true),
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
          double valueExclGst = _toDouble(entry['value']);
          double gstAmount = _toDouble(entry['gstAmount']);
          double debitAmount = _toDouble(entry['totalValue']);
          double creditAmount = _toDouble(entry['paid_amount']);

          runningBalance += debitAmount - creditAmount;

          return pw.TableRow(
            children: [
              _buildTableCell(_formatDate(entry['date'] ?? '')),
              _buildTableCell(entry['supply_location'] ??
                  entry['location_description'] ??
                  ''),
              _buildTableCell(entry['invoicenumber']?.toString() ?? ''),
              _buildTableCell(_formatNumber(_toDouble(entry['quantity']))),
              _buildTableCell(entry['fueltype_description'] ?? ''),
              _buildTableCell(_toDouble(entry['fuel_rate']).toStringAsFixed(2)),
              _buildTableCell(_formatNumber(valueExclGst)),
              _buildTableCell('${entry['gst'] ?? 0}%'),
              _buildTableCell(_formatNumber(gstAmount)),
              _buildTableCell(_formatNumber(debitAmount)),
              _buildTableCell(_formatNumber(creditAmount)),
              _buildTableCell(_formatNumber(runningBalance)),
            ],
          );
        }).toList(),

        // Total Row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _buildTableCell('TOTAL', isHeader: true),
            _buildTableCell('', isHeader: true),
            _buildTableCell('', isHeader: true),
            _buildTableCell(_formatNumber(totalQuantity), isHeader: true),
            _buildTableCell('', isHeader: true),
            _buildTableCell('', isHeader: true),
            _buildTableCell(_formatNumber(totalValueExclGst), isHeader: true),
            _buildTableCell('', isHeader: true),
            _buildTableCell(_formatNumber(totalGstAmount), isHeader: true),
            _buildTableCell(_formatNumber(totalDebitAmount), isHeader: true),
            _buildTableCell(_formatNumber(totalCreditAmount), isHeader: true),
            _buildTableCell(_formatNumber(finalBalance), isHeader: true),
          ],
        ),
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

  static String _formatNumber(double value) {
    // Format number with commas and no decimal places
    final formatter = NumberFormat('#,###');
    return formatter.format(value.round());
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Remove any currency symbols, commas, or extra spaces
      String cleanValue = value.toString().replaceAll(RegExp(r'[^\d.-]'), '');
      return double.tryParse(cleanValue) ?? 0.0;
    }
    // Try to convert any other type to string first, then to double
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static String _formatDate(String isoDate) {
    try {
      final DateTime parsedDate = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yy').format(parsedDate);
    } catch (_) {
      return isoDate;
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
                    'Opening Balance: Rs ${_formatNumber(openingBalance)}',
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
