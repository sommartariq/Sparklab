import 'dart:convert';
import 'package:http/http.dart' as http;

class FueltypesApiService {
  final baseUrl = "https://msebackend02.sparklab.pk/api/fueltype";

  Future<List<Map<String, dynamic>>> fetchFuelTypes() async {
    final response = await http.get(Uri.parse('$baseUrl/get'));
    if (response.statusCode == 200) {
      final List fueltypes = jsonDecode(response.body)['data'];
      print("Fuel Types data: $fueltypes");

      return fueltypes.map((fuel) {
        print("Processing fuel: $fuel");
        final id = fuel['id'];
        print("Fuel ID: $id");

        return {
          'id': id,
          'description': fuel['description'] ?? '',
          'rate': fuel['rate']?.toString() ?? '',
          'gst': fuel['gst']?.toString() ?? '',
          'active': fuel['active']?.toString() ?? 'N',
        };
      }).toList();
    } else {
      throw Exception('Failed to load fuel types');
    }
  }

  Future<void> createFuelTypes(
      String description, String rate, String gst, String active) async {
    try {
      print("Creating fuel type with:");
      print("Description: $description");
      print("Rate: $rate");
      print("GST: $gst");
      print("Active: $active");

      final requestBody = {
        'description': description,
        'rate': rate,
        'active': active,
        'gst': gst,
      };

      print("Request body: ${jsonEncode(requestBody)}");

      final response = await http.post(
        Uri.parse('$baseUrl/create'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      print("Create API response status: ${response.statusCode}");
      print("Create API response headers: ${response.headers}");
      print("Create API response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Fuel type created successfully");
      } else {
        final errorMessage =
            'Failed to create Fuel Types. Status: ${response.statusCode}, Body: ${response.body}';
        print("Error: $errorMessage");
        throw Exception(errorMessage);
      }
    } catch (e) {
      print("Exception during createFuelTypes: $e");
      rethrow;
    }
  }

  // Add this method to your FueltypesApiService class

  Future<void> updateFuelTypes(String id, String description, String rate,
      String gst, String active) async {
    try {
      final url =
          Uri.parse('$baseUrl/edit/$id'); // Adjust the endpoint as needed
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          // Add any required authentication headers here
        },
        body: jsonEncode({
          'description': description,
          'rate': rate,
          'active': active,
          'gst': gst,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update fuel type: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating fuel type: $e');
    }
  }

  Future<void> deleteFuelTypes(String id) async {
    try {
      print("Deleting fuel type with ID: $id");

      final response = await http.delete(
        Uri.parse('$baseUrl/delete/$id'),
        headers: {
          'Accept': 'application/json',
        },
      );

      print("Delete API response status: ${response.statusCode}");
      print("Delete API response body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to delete Fuel Types. Status: ${response.statusCode}');
      }
    } catch (e) {
      print("Exception during deleteFuelTypes: $e");
      rethrow;
    }
  }
}
