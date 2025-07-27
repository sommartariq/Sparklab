  import 'dart:convert';
  import 'dart:io';
  import 'package:http/http.dart' as http;
  import 'package:path/path.dart';

  class SupplylogApi {
    final baseUrl = "https://msebackend02.sparklab.pk/api/supplylog";

    Future<List<Map<String, dynamic>>> fetchSupplyLog() async {
      final response = await http.get(Uri.parse('$baseUrl/get'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final List supplylog = jsonResponse['data'];

        return supplylog.map((supply) {
          return {
            'id': supply['id'],
            'date': supply['date'] ?? '',
            'invoicenumber': supply['invoicenumber'] ?? '',
            'vehicleweight': supply['vehicleweight'] ?? '',
            'vendor_id': supply['vendor_id'] ?? '',
            'vendor_description': supply['vendor_description'] ?? '',
            'location_id': supply['location_id'] ?? '',
            'location_description': supply['location_description'] ?? '',
            'quantity': supply['quantity']?.toString() ?? '0',
            'rate': supply['rate']?.toString() ?? '0',
            'value': supply['value']?.toString() ?? '0',
            'gst': supply['gst']?.toString() ?? '0',
            'gstAmount': supply['gstAmount']?.toString() ?? '0',
            'totalValue': supply['totalValue']?.toString() ?? '0',
            'vehiclephoto': supply['vehiclephoto'] ?? '',
            'invoicepdf': supply['invoicepdf'] ?? '',
            'isApproved':
                (supply['isApproved'] == 1 || supply['isApproved'] == true),
            'fueltype_id': supply['fueltype_id'] ?? '',
            'fueltype_description': supply['fueltype_description'] ?? 'N/A',
            'fueltype_rate': supply['fueltype_rate']?.toString() ?? '0',
            'fuel_rate': supply['fuel_rate']?.toString() ?? '0',
            'paid_amount': supply['paid_amount']?.toString() ?? '0',
          };
        }).toList();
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
      File? vehiclephoto, // <-- Made nullable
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

      // ✅ Only add vehiclephoto if not null and exists
      if (vehiclephoto != null && vehiclephoto.existsSync()) {
        request.files.add(await http.MultipartFile.fromPath(
          'vehiclephoto',
          vehiclephoto.path,
          filename: basename(vehiclephoto.path),
        ));
      }

      if (invoicepdf != null && invoicepdf.existsSync()) {
        request.files.add(await http.MultipartFile.fromPath(
          'invoicepdf',
          invoicepdf.path,
          filename: basename(invoicepdf.path),
        ));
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
      File? vehiclephoto, // <-- Also make nullable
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

      if (vehiclephoto != null && vehiclephoto.existsSync()) {
        request.files.add(await http.MultipartFile.fromPath(
          'vehiclephoto',
          vehiclephoto.path,
          filename: basename(vehiclephoto.path),
        ));
      }

      if (invoicepdf != null && invoicepdf.existsSync()) {
        request.files.add(await http.MultipartFile.fromPath(
          'invoicepdf',
          invoicepdf.path,
          filename: basename(invoicepdf.path),
        ));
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
