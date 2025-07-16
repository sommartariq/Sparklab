import 'dart:convert';
import 'package:http/http.dart' as http;

class VendorApiService {
  final baseUrl = "https://msebackend02.sparklab.pk/api/vendor";

  Future<List<Map<String, dynamic>>> fetchVendors() async {
    final response = await http.get(Uri.parse('$baseUrl/get'));
    if (response.statusCode == 200) {
      final List vendors = jsonDecode(response.body)['data'];
      print("Vendor data: $vendors");

      return vendors.map((vendor) {
        print("Processing vendor: $vendor");
        final id = vendor['id'];
        print("Vendor ID: $id");

        return {
          'id': id,
          'description': vendor['description'] ?? '',
          'active': vendor['active']?.toString() ?? 'N',
        };
      }).toList();
    } else {
      throw Exception('Failed to load vendors');
    }
  }

  Future<void> createVendor(
      String id, String description, String active) async {
    final response = await http.post(
      Uri.parse('$baseUrl/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id, // Ensure id is a string or null
        'description': description,
        'active': active
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create vendor');
    }
  }

  Future<void> editVendor(String id, String description, String active) async {
    final response = await http.put(
      Uri.parse('$baseUrl/edit/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'description': description, 'active': active}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to edit vendor');
    }
  }

  Future<void> deleteVendor(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete vendor');
    }
  }
}
