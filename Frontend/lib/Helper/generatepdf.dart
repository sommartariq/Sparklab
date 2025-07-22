import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

class LedgerPDFGenerator {
  static Future<pw.Document> generateSingleLedgerPDF(
      Map<String, dynamic> log) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Supplier Ledger Detail',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                _buildRow('Date:', _formatDate(log['date'] ?? '')),
                _buildRow('Vendor:', log['vendor_description'] ?? ''),
                _buildRow('Location:', log['location_description'] ?? ''),
                _buildRow('Invoice #:', log['invoicenumber'] ?? ''),
                _buildRow('Quantity:', log['quantity']?.toString() ?? ''),
                _buildRow('Fuel Type:', log['fueltype_description'] ?? ''),
                _buildRow('Fuel Rate:', '${log['fuel_rate'] ?? ''} Rs'),
                _buildRow('Value (excl. GST):', '${log['value'] ?? ''} Rs'),
                _buildRow('GST %:', '${log['gst'] ?? ''}%'),
                _buildRow('Total:', '${log['totalValue'] ?? ''} Rs'),
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Expanded(
            flex: 2,
            child: pw.Text(label,
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          ),
          pw.Expanded(
            flex: 3,
            child: pw.Text(value, style: pw.TextStyle(fontSize: 14)),
          ),
        ],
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
}
