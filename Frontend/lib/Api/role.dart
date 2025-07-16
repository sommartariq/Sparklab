import 'dart:convert';
import 'package:http/http.dart' as http;

class RoleApiService {
  final baseUrl = "https://msebackend02.sparklab.pk/api/role";

  Future<List<Map<String, dynamic>>> fetchRoles() async {
    final response = await http.get(Uri.parse('$baseUrl/get'));
    if (response.statusCode == 200) {
      final List roles = jsonDecode(response.body)['data'];
      print("Roles data: $roles");

      return roles.map((role) {
        print("Processing role: $role");
        final id = role['id'];
        print("Role ID: $id");

        return {
          'id': id,
          'description': role['description'] ?? '',
          'active': role['active']?.toString() ?? 'N',
          'permissions': role['permissions'],
        };
      }).toList();
    } else {
      throw Exception('Failed to load roles');
    }
  }

  Future<void> createRole(String id, String description, String active) async {
    final response = await http.post(
      Uri.parse('$baseUrl/create'),
      headers: {'Content-Type': 'application/json'},
      body:
          jsonEncode({'id': id, 'description': description, 'active': active}),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create role');
    }
  }

  Future<void> editRole(String id, String description, String active) async {
    final response = await http.put(
      Uri.parse('$baseUrl/edit/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'description': description, 'active': active}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to edit role');
    }
  }

  Future<void> deleteRole(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete role');
    }
  }

  Future<void> updatePermissions(
      String roleId, Map<String, bool> permissions) async {
    final url = Uri.parse('$baseUrl/permissions/$roleId');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'permissions': permissions,
      }),
    );

    if (response.statusCode == 200) {
      print('Permissions updated successfully');
    } else {
      print('Failed to update permissions: ${response.body}');
      throw Exception('Failed to update permissions');
    }
  }
}
