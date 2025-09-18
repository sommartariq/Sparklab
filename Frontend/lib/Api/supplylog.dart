import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

import 'ApiUrls.dart';

class SupplylogApi {
  final baseUrl = "${ApiUrls.baseUrl}/supplylog";

  Future<List<Map<String, dynamic>>> fetchSupplyLog() async {
    final response = await http.get(Uri.parse('$baseUrl/get'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      final List supplylog = jsonResponse['data'];

      return List<Map<String, dynamic>>.from(supplylog.reversed);
    } else {
      throw Exception('Failed to load supply log');
    }
  }

  Future<void> createSupplyLog(
    String date,
    String invoicenumber,
    String quantity,
    String vendor_id,
    String location_id,
    String fueltype_id,
    String fuel_rate,
    String value,
    String gst,
    String gstAmount,
    String totalValue,
    File? invoiceimage,
    File? invoicepdf,
  ) async {
    var uri = Uri.parse('$baseUrl/create');
    var request = http.MultipartRequest('POST', uri);

    request.fields['date'] = date;
    request.fields['invoicenumber'] = invoicenumber;
    request.fields['quantity'] = quantity;
    request.fields['vendor_id'] = vendor_id;
    request.fields['fueltype_id'] = fueltype_id;
    request.fields['location_id'] = location_id;
    request.fields['fuel_rate'] = fuel_rate;
    request.fields['value'] = value;
    request.fields['gst'] = gst;
    request.fields['gstAmount'] = gstAmount;
    request.fields['totalValue'] = totalValue;

    if (invoiceimage != null && invoiceimage.existsSync()) {
      request.files.add(
        await http.MultipartFile.fromPath('invoiceimage', invoiceimage.path, filename: basename(invoiceimage.path)),
      );
    }

    if (invoicepdf != null && invoicepdf.existsSync()) {
      request.files.add(
        await http.MultipartFile.fromPath('invoicepdf', invoicepdf.path, filename: basename(invoicepdf.path)),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw Exception('Failed to create supply log: ${response.body}');
    }
  }

  Future<void> editSupplyLog(
    String id,
    String date,
    String invoicenumber,
    String quantity,
    String vendor_id,
    String location_id,
    String fueltype_id,
    String fuel_rate,
    String paid_amount,
    String value,
    String gst,
    String gstAmount,
    String totalValue,
    File? invoiceimage, // <-- Also make nullable
    File? invoicepdf,
  ) async {
    var uri = Uri.parse('$baseUrl/edit/$id');
    var request = http.MultipartRequest('PUT', uri);

    request.fields['_method'] = 'PUT';
    request.fields['date'] = date;
    request.fields['invoicenumber'] = invoicenumber;
    request.fields['quantity'] = quantity;
    request.fields['vendor_id'] = vendor_id;
    request.fields['location_id'] = location_id;
    request.fields['fueltype_id'] = fueltype_id;
    request.fields['fuel_rate'] = fuel_rate;
    request.fields['paid_amount'] = paid_amount;
    request.fields['value'] = value;
    request.fields['gst'] = gst;
    request.fields['gstAmount'] = gstAmount;
    request.fields['totalValue'] = totalValue;

    if (invoiceimage != null && invoiceimage.existsSync()) {
      request.files.add(
        await http.MultipartFile.fromPath('invoiceimage', invoiceimage.path, filename: basename(invoiceimage.path)),
      );
    }

    if (invoicepdf != null && invoicepdf.existsSync()) {
      request.files.add(
        await http.MultipartFile.fromPath('invoicepdf', invoicepdf.path, filename: basename(invoicepdf.path)),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception('Failed to edit supply log');
    }
  }

  Future<void> deleteSupplyLog(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete supply log');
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
