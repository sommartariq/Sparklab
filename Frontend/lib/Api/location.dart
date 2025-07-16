import 'dart:convert';
import 'package:http/http.dart' as http;

class LoactionApiService {
  final baseUrl = "https://msebackend02.sparklab.pk/api/location";

  Future<List<Map<String, dynamic>>> fetchLocations() async {
    final response = await http.get(Uri.parse('$baseUrl/get'));
    if (response.statusCode == 200) {
      final List locations = jsonDecode(response.body)['data'];
      print("Location data: $locations");

      return locations.map((location) {
        print("Processing location: $location");
        final id = location['id'];
        print("Location ID: $id");

        return {
          'id': id,
          'description': location['description'] ?? '',
          'active': location['active']?.toString() ?? 'N',
        };
      }).toList();
    } else {
      throw Exception('Failed to load locations');
    }
  }

  Future<void> createLocation(String description, String active) async {
    final response = await http.post(
      Uri.parse('$baseUrl/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'description': description, 'active': active}),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create location');
    }
  }

  Future<void> editLocation(
      String id, String description, String active) async {
    final response = await http.put(
      Uri.parse('$baseUrl/edit/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'description': description, 'active': active}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to edit location');
    }
  }

  Future<void> deleteLocation(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete location');
    }
  }
}
