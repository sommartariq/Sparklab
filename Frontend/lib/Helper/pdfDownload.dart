import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';

Future<void> downloadAndOpenPdf(String url, BuildContext context) async {
  final dir = await getTemporaryDirectory();
  final filePath = "${dir.path}/invoice.pdf";

  // Show loader dialog with progress
  ValueNotifier<double> progress = ValueNotifier(0);

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (_, value, __) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [CircularProgressIndicator(value: value > 0 ? value : null)],
              );
            },
          ),
        ),
      );
    },
  );

  try {
    Dio dio = Dio();

    await dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          progress.value = received / total;
        }
      },
    );

    Navigator.of(context).pop(); // Close loader

    await OpenFile.open(filePath);

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PDF downloaded & opened")));
  } catch (e) {
    Navigator.of(context).pop();
    print(e);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
  }
}

// Future<void> downloadAndOpenPdf(String url, BuildContext context) async {
//   final dir = await getTemporaryDirectory();
//   final filePath = "${dir.path}/invoice.pdf";
//
//   // Show loader dialog
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (ctx) {
//       return Dialog(
//         insetPadding: const EdgeInsets.all(16),
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: SizedBox(height: 60, width: 60, child: const Center(child: CircularProgressIndicator())),
//         ),
//       );
//     },
//   );
//
//   try {
//     // Temporary directory
//     final dir = await getTemporaryDirectory();
//     final filePath = "${dir.path}/invoice_${DateTime.now().millisecondsSinceEpoch}.pdf";
//
//     // Download file
//     final response = await http.get(Uri.parse(url));
//     if (response.statusCode != 200) throw Exception("Failed to download PDF");
//
//     final file = File(filePath);
//     await file.writeAsBytes(response.bodyBytes);
//
//     // Open file
//     await OpenFile.open(file.path);
//
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("PDF downloaded & opened")));
//   } catch (e) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
//   }
// }
