import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show Uint8List, rootBundle;

class LedgerPDFGenerator {
  static Future<pw.Document> generateSingleLedgerPDF(
    List<Map<String, dynamic>> supplyEntries, {
    double openingBalance = 0.0,
    DateTime? fromDate,
    DateTime? toDate,
    List<Map<String, dynamic>> payments = const [],
  }) async {
    String dateRangeText = '';
    if (fromDate != null && toDate != null) {
      final formatter = DateFormat('dd/MM/yyyy');
      dateRangeText =
          'From: ${formatter.format(fromDate)}   To: ${formatter.format(toDate)}';

      // Note: Date filtering is already done in the main Ledger class,
      // so we don't need to filter again here. Just use the data as-is.
    }

    final pdf = pw.Document();
    if (supplyEntries.isEmpty && payments.isEmpty) {
      pdf.addPage(pw.Page(
          build: (_) => pw.Center(
              child:
                  pw.Text('No data available for the selected date range'))));
      return pdf;
    }

    final log = supplyEntries.isNotEmpty ? supplyEntries.first : payments.first;
    final vendorDesc = log['vendor_description'] ?? log['vendor'] ?? '';
    final locationDesc = log['location_description'] ?? '';

    Uint8List? logoBytes;
    try {
      logoBytes = await rootBundle
          .load('assets/logo/mills.png')
          .then((d) => d.buffer.asUint8List());
    } catch (e) {
      // Logo not found, continue without logo
      print('Logo not found: $e');
    }

    final table =
        _buildLedgerTable(supplyEntries, openingBalance, payments: payments);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (ctx) => [
          pw.Row(
            children: [
              if (logoBytes != null)
                pw.Image(pw.MemoryImage(logoBytes), height: 60, width: 120),
              pw.Spacer(),
              pw.Text(
                'Vendor Ledger',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Vendor: $vendorDesc',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          if (dateRangeText.isNotEmpty)
            pw.Text(
              dateRangeText,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          pw.SizedBox(height: 10),
          if (locationDesc.isNotEmpty)
            pw.Text(
              'Location: $locationDesc',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                  color: PdfColors.grey100,
                ),
                child: pw.Text(
                  'Opening Balance: Rs ${_formatNumber(openingBalance)}',
                  style: pw.TextStyle(
                      fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          table,
        ],
      ),
    );

    return pdf;
  }

  static pw.Widget _buildLedgerTable(
    List<Map<String, dynamic>> entries,
    double openingBalance, {
    List<Map<String, dynamic>> payments = const [],
  }) {
    double runningBalance = openingBalance;
    final allEntries = [
      ...entries.map((e) => {...e, 'entry_type': 'supply'}),
      ...payments.map((p) => {...p, 'entry_type': 'payment'}),
    ];

    // Sort by date
    allEntries.sort((a, b) {
      final dateA = DateTime.tryParse(a['date'] ?? '') ?? DateTime(2000);
      final dateB = DateTime.tryParse(b['date'] ?? '') ?? DateTime(2000);
      return dateA.compareTo(dateB);
    });

    double totalQuantity = 0;
    double totalValueExclGst = 0;
    double totalGstAmount = 0;
    double totalDebitAmount = 0;
    double totalCreditAmount = 0;

    final rows = <pw.TableRow>[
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
    ];

    for (var entry in allEntries) {
      if (entry['entry_type'] == 'supply') {
        double quantity = _toDouble(entry['quantity']);
        double rate = _toDouble(entry['fuel_rate']);
        double gstPercent = _toDouble(entry['gst']);
        double valueExclGst = quantity * rate;
        double gstAmount = (valueExclGst * gstPercent) / 100;
        double debitAmount = valueExclGst + gstAmount;
        double creditAmount = _toDouble(entry['paid_amount']);

        runningBalance += debitAmount - creditAmount;

        totalQuantity += quantity;
        totalValueExclGst += valueExclGst;
        totalGstAmount += gstAmount;
        totalDebitAmount += debitAmount;
        totalCreditAmount += creditAmount;

        rows.add(pw.TableRow(children: [
          _buildTableCell(_formatDate(entry['date'] ?? '')),
          _buildTableCell(
              entry['supply_location'] ?? entry['location_description'] ?? ''),
          _buildTableCell(entry['invoicenumber']?.toString() ?? ''),
          _buildTableCell(_formatNumber(quantity)),
          _buildTableCell(entry['fueltype_description'] ?? ''),
          _buildTableCell(rate.toStringAsFixed(2)),
          _buildTableCell(_formatNumber(valueExclGst)),
          _buildTableCell('$gstPercent%'),
          _buildTableCell(_formatNumber(gstAmount)),
          _buildTableCell(_formatNumber(debitAmount)),
          _buildTableCell(_formatNumber(creditAmount)),
          _buildTableCell(_formatNumber(runningBalance)),
        ]));
      } else if (entry['entry_type'] == 'payment') {
        double creditAmount = _toDouble(entry['chequeamount']);
        runningBalance -= creditAmount;
        totalCreditAmount += creditAmount;

        rows.add(pw.TableRow(children: [
          _buildTableCell(_formatDate(entry['date'] ?? '')),
          _buildTableCell('Payment - Cheque No: ${entry['chequeno'] ?? 'N/A'}'),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(''),
          _buildTableCell(_formatNumber(creditAmount)),
          _buildTableCell(_formatNumber(runningBalance)),
        ]));
      }
    }

    // Add total row
    rows.add(pw.TableRow(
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
        _buildTableCell(_formatNumber(runningBalance), isHeader: true),
      ],
    ));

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
      children: rows,
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 11,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: PdfColors.black,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static String _formatNumber(double value) {
    if (value == 0) return '0';
    final formatter = NumberFormat('#,###.##');
    return formatter.format(value);
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      String cleanValue = value.toString().replaceAll(RegExp(r'[^\d.-]'), '');
      return double.tryParse(cleanValue) ?? 0.0;
    }
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static String _formatDate(String isoDate) {
    try {
      final DateTime parsedDate = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yy').format(parsedDate);
    } catch (e) {
      return isoDate;
    }
  }
}
