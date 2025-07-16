import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../Helper/pdf.dart';

class Pdf extends StatelessWidget {
  final Map<String, dynamic> log; // ✅ Add this

  const Pdf({Key? key, required this.log}) : super(key: key); // ✅ Require log in constructor

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await downloadInvoicePdf(context, log); // ✅ Now passing both required args
      },
      child: Container(
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(1.5.w),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Icon(
          Icons.picture_as_pdf,
          color: Colors.red.shade600,
          size: 5.w,
        ),
      ),
    );
  }

  Future<void> downloadInvoicePdf(BuildContext context, Map<String, dynamic> log) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Generating PDF...'),
              ],
            ),
          );
        },
      );

      await PdfGeneratorService.generateAndDownloadInvoice(log);

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice PDF downloaded successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
