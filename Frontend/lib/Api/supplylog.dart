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
      print("Supply Log data: $supplylog");

      return supplylog.map((supply) {
        print("Processing supply: $supply");
        final id = supply['id'];
        print("Supply Log ID: $id");

        return {
          'id': id,
          'date': supply['date'] ?? '',
          'vehiclenumber': supply['vehiclenumber'] ?? '',
          'vehicleweight': supply['vehicleweight'] ?? '',
          'vendor_id': supply['vendor_id'] ?? '',
          'vendor_description': supply['vendor_description'] ?? '',
          'location_id': supply['location_id'] ?? '',
          'location_description': supply['location_description'] ?? '',
          'vehiclephoto': supply['vehiclephoto'] ?? '',
          'weightslip': supply['weightslip'] ?? '',
          'isApproved':
              (supply['isApproved'] == 1) || (supply['isApproved'] == true),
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
    String vehiclenumber,
    String vehicleweight,
    String vendor_id,
    String location_id,
    String fueltype_id,
    String fuel_rate,
    File vehiclephoto,
    File weightslip,
  ) async {
    var uri = Uri.parse('$baseUrl/create');
    var request = http.MultipartRequest('POST', uri);

    // Log input values
    print('--- Creating Supply Log ---');
    print('Date: $date');
    print('Vehicle Number: $vehiclenumber');
    print('Vehicle Weight: $vehicleweight');
    print('Vendor ID: $vendor_id');
    print('Fuel Type ID: $fueltype_id');
    print('Location ID: $location_id');
    print('Fuel Rate: $fuel_rate');
    print('Vehicle Photo Exists: ${vehiclephoto.existsSync()}');
    print('Weight Slip Exists: ${weightslip.existsSync()}');
    print('Vehicle Photo Path: ${vehiclephoto.path}');
    print('Weight Slip Path: ${weightslip.path}');
    print('---------------------------');

    // Add text fields
    request.fields['date'] = date;
    request.fields['vehiclenumber'] = vehiclenumber;
    request.fields['vehicleweight'] = vehicleweight;
    request.fields['vendor_id'] = vendor_id;
    request.fields['fueltype_id'] = fueltype_id;
    request.fields['location_id'] = location_id;
    request.fields['fuel_rate'] = fuel_rate;

    // Add files
    request.files.add(await http.MultipartFile.fromPath(
      'vehiclephoto',
      vehiclephoto.path,
      filename: basename(vehiclephoto.path),
    ));

    request.files.add(await http.MultipartFile.fromPath(
      'weightslip',
      weightslip.path,
      filename: basename(weightslip.path),
    ));

    // Send the request
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    // Log full response
    print('Response Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode != 201) {
      throw Exception('Failed to create supply log: ${response.body}');
    }
  }

  Future<void> editSupplyLog(
    String id,
    String date,
    String vehiclenumber,
    String vehicleweight,
    String vendor_id,
    String location_id,
    String fueltype_id,
    String fuel_rate,
    String paid_amount,
    File vehiclephoto,
    File weightslip,
  ) async {
    var uri = Uri.parse('$baseUrl/edit/$id');
    var request = http.MultipartRequest('PUT', uri);

    // Log values before sending
    print('--- Editing Supply Log ---');
    print('ID: $id');
    print('Date: $date');
    print('Vehicle Number: $vehiclenumber');
    print('Vehicle Weight: $vehicleweight');
    print('Vendor ID: $vendor_id');
    print('Location ID: $location_id');
    print('Fuel Type ID: $fueltype_id');
    print('Fuel Rate: $fuel_rate');
    print('Vehicle Photo Exists: ${vehiclephoto.existsSync()}');
    print('Vehicle Photo Path: ${vehiclephoto.path}');
    print('Weight Slip Exists: ${weightslip.existsSync()}');
    print('Weight Slip Path: ${weightslip.path}');
    print('---------------------------');

    // Add method override
    request.fields['_method'] = 'PUT';

    // Add text fields
    request.fields['date'] = date;
    request.fields['vehiclenumber'] = vehiclenumber;
    request.fields['vehicleweight'] = vehicleweight;
    request.fields['vendor_id'] = vendor_id;
    request.fields['location_id'] = location_id;
    request.fields['fueltype_id'] = fueltype_id;
    request.fields['fuel_rate'] = fuel_rate;
    request.fields['paid_amount'] = paid_amount;

    // Add files (only if the files are not null)
    if (vehiclephoto.existsSync()) {
      request.files.add(await http.MultipartFile.fromPath(
        'vehiclephoto',
        vehiclephoto.path,
        filename: basename(vehiclephoto.path),
      ));
    }

    if (weightslip.existsSync()) {
      request.files.add(await http.MultipartFile.fromPath(
        'weightslip',
        weightslip.path,
        filename: basename(weightslip.path),
      ));
    }

    // Send the request
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    print('Response status code: ${response.statusCode}');
    print('Response body: ${response.body}');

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

    try {
      final response = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'isApproved': isApproved}),
      );

      print('Approval update response: ${response.statusCode}');
      print('Approval update body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to update approval status');
      }
    } catch (e) {
      print('Error updating approval: $e');
      throw Exception('Error updating approval status');
    }
  }
}
