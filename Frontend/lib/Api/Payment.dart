import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class PaymentlogApi {
  final baseUrl = "https://msebackend02.sparklab.pk/api/paymentlog";

  Future<List<Map<String, dynamic>>> fetchPaymentLog() async {
    final response = await http.get(Uri.parse('$baseUrl/get'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      final List paymentlog = jsonResponse['data'];

      print(paymentlog);
      print('Response Body: ${response.body}');
      return paymentlog.map((payment) {
        return {
          'id': payment['id'],
          'date': payment['date'] ?? '',
          'chequeno': payment['chequeno'] ?? '',
          'vendor_id': payment['vendor_id'] ?? '',
          'vendor': payment['vendor_description'] ?? '',
          'chequeamount': payment['chequeamount'] ?? '',
          'chequepdf': payment['chequePdf'] ?? '',
          'chequeimage': payment['chequeImage'] ?? '',
        };
      }).toList();
    } else {
      throw Exception('Failed to load Payment log');
    }
  }

  Future<void> createPaymentLog(
    String date,
    String chequeno,
    String vendor_id,
    String chequeamount,
    File? chequepdf,
    File? chequeimage,
  ) async {
    var uri = Uri.parse('$baseUrl/create');
    var request = http.MultipartRequest('POST', uri);

    request.fields['date'] = date;
    request.fields['chequeno'] = chequeno;
    request.fields['vendor_id'] = vendor_id;
    request.fields['chequeamount'] = chequeamount;

    // ✅ Only add vehiclephoto if not null and exists
    if (chequeimage != null && chequeimage.existsSync()) {
      request.files.add(await http.MultipartFile.fromPath(
        'chequeimage',
        chequeimage.path,
        filename: basename(chequeimage.path),
      ));
    }

    if (chequepdf != null && chequepdf.existsSync()) {
      request.files.add(await http.MultipartFile.fromPath(
        'chequepdf',
        chequepdf.path,
        filename: basename(chequepdf.path),
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw Exception('Failed to create supply log: ${response.body}');
    }
  }

  Future<void> editPaymentLog(
    String id,
    String date,
    String chequeno,
    String vendor_id,
    String chequeamount,
    File? chequepdf,
    File? chequeimage,
  ) async {
    var uri = Uri.parse('$baseUrl/edit/$id');
    var request = http.MultipartRequest('PUT', uri);

    request.fields['_method'] = 'PUT';
    request.fields['date'] = date;
    request.fields['chequeno'] = chequeno;
    request.fields['vendor_id'] = vendor_id;
    request.fields['chequeamount'] = chequeamount;

    if (chequeimage != null && chequeimage.existsSync()) {
      request.files.add(await http.MultipartFile.fromPath(
        'chequeimage',
        chequeimage.path,
        filename: basename(chequeimage.path),
      ));
    }

    if (chequepdf != null && chequepdf.existsSync()) {
      request.files.add(await http.MultipartFile.fromPath(
        'chequepdf',
        chequepdf.path,
        filename: basename(chequepdf.path),
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception('Failed to edit Payment log');
    }
  }

  Future<void> deletePaymentLog(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete Payment log');
    }
  }

  Future<void> updateApprovalStatus(String id, bool isApproved) async {
    final uri = Uri.parse('$baseUrl/approve/$id');

    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'isApproved': isApproved}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update approval status');
    }
  }
}
