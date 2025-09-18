import 'dart:convert';
import 'package:http/http.dart' as http;

import 'ApiUrls.dart';

class ledgerApi {
  final baseUrl = "${ApiUrls.baseUrl}/supplierledger";

  Future<List<Map<String, dynamic>>> fetchSupplierLedger() async {
    final response = await http.get(Uri.parse('$baseUrl/get/ledger'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      final List supplyledger = jsonResponse['data'];

      return supplyledger.map((supply) {
        return {
          'id': supply['id'],
          'date': supply['date'] ?? '',
          'invoicenumber': supply['invoicenumber'] ?? '',
          'vendor_id': supply['vendor_id'] ?? '',
          'vendor_description': supply['vendor_description'] ?? '',
          'location_id': supply['location_id'] ?? '',
          'location_description': supply['location_description'] ?? '',
          'quantity': supply['quantity']?.toString() ?? '0',
          'value': supply['value']?.toString() ?? '0',
          'gst': supply['gst']?.toString() ?? '0',
          'gstAmount': supply['gstAmount']?.toString() ?? '0',
          'totalValue': supply['totalValue']?.toString() ?? '0',
          'fueltype_id': supply['fueltype_id'] ?? '',
          'fueltype_description': supply['fueltype_description'] ?? 'N/A',
          'fueltype_rate': supply['fueltype_rate']?.toString() ?? '0',
          'fuel_rate': supply['fuel_rate']?.toString() ?? '0',
          'paid_amount': supply['paid_amount']?.toString() ?? '0',
        };
      }).toList();
    } else {
      throw Exception('Failed to load supply ledger');
    }
  }

  Future<void> createSupplierLedger(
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
    String paid_amount,
  ) async {
    var uri = Uri.parse('$baseUrl/create/ledger');

    final response = await http.post(
      uri,
      body: {
        'date': date,
        'invoicenumber': invoicenumber,
        'quantity': quantity,
        'vendor_id': vendor_id,
        'location_id': location_id,
        'fueltype_id': fueltype_id,
        'fuel_rate': fuel_rate,
        'value': value,
        'gst': gst,
        'gstAmount': gstAmount,
        'totalValue': totalValue,
        'paid_amount': paid_amount,
      },
    );
    print("🔁 Response received (status: ${response.statusCode})");
    print("🔎 Response body: ${response.body}");

    print('Sending ledger data:');
    print({
      'date': date,
      'invoicenumber': invoicenumber,
      'quantity': quantity,
      'vendor_id': vendor_id,
      'location_id': location_id,
      'fueltype_id': fueltype_id,
      'fuel_rate': fuel_rate,
      'value': value,
      'gst': gst,
      'gstAmount': gstAmount,
      'totalValue': totalValue,
      'paid_amount': paid_amount
    });

    if (response.statusCode != 201) {
      throw Exception('Failed to create ledger: ${response.body}');
    }
  }

  Future<void> editSupplierLedger(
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
  ) async {
    var uri = Uri.parse('$baseUrl/edit/ledger/$id');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        '_method': 'PUT',
        'date': date,
        'invoicenumber': invoicenumber,
        'quantity': quantity,
        'vendor_id': vendor_id,
        'location_id': location_id,
        'fueltype_id': fueltype_id,
        'fuel_rate': fuel_rate,
        'paid_amount': paid_amount,
        'value': value,
        'gst': gst,
        'gstAmount': gstAmount,
        'totalValue': totalValue,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to edit ledger: ${response.body}');
    }
  }

  Future<void> deleteSupplierLedger(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/ledger/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete supply ledger');
    }
  }

  Future<void> updateApprovalStatusledger(String id, bool isApproved) async {
    final uri = Uri.parse('$baseUrl/approve/ledger/$id');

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
