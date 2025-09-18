import 'dart:convert';
import 'package:http/http.dart' as http;

import 'ApiUrls.dart';

class AssignmentApi {
  final String baseUrl = "${ApiUrls.baseUrl}/assignment";

  /// Assigns fuel types to a vendor
  Future<void> assignFuelTypes(
      String vendorId, List<Map<String, dynamic>> fuelTypes) async {
    final payload = {
      "vendorId": vendorId,
      "assignments": fuelTypes,
    };

    final response = await http.post(
      Uri.parse("$baseUrl/assign"),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to assign fuel types: ${response.body}");
    }

    print("Assignment successful: ${response.body}");
  }

  /// Fetches assigned fuel types for a vendor
  Future<List<Map<String, dynamic>>> fetchAssignedFuelTypes(
      String vendorId) async {
    final response = await http.get(Uri.parse("$baseUrl/assigned/$vendorId"));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("Assigned fuel types: ${data['data']}");
      return List<Map<String, dynamic>>.from(data['data']);
    } else {
      throw Exception("Failed to fetch assigned fuel types: ${response.body}");
    }
  }
}
