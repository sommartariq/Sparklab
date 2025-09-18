import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';

Future<void> downloadAndOpenImage(String url, BuildContext context) async {
  try {
    // Permission
    var status = await Permission.storage.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Storage permission denied")));
      return;
    }

    // Download image
    var response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception("Failed to download image");
    }

    // Save file in documents dir
    Directory appDocDir = await getApplicationDocumentsDirectory();
    String filePath = "${appDocDir.path}/downloaded_${DateTime.now().millisecondsSinceEpoch}.jpg";
    File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);

    // Open image
    await OpenFile.open(file.path);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Image downloaded & opened")));
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
  }
}
