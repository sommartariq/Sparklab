import 'dart:convert';
import 'package:http/http.dart' as http;

import 'ApiUrls.dart';

class AuthRegisterService {
  final String baseUrl = '${ApiUrls.baseUrl}/auth';

  Future<Map<String, dynamic>> registerUser({
    required String email,
    required String username,
    required String password,
    required int roleId,
    required int locationId,
  }) async {
    final url = Uri.parse('$baseUrl/register');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'username': username,
        'password': password,
        'roleId': roleId,
        'locationId': locationId,
      }),
    );

    if (response.statusCode == 201) {
      return {
        'success': true,
        'data': jsonDecode(response.body),
      };
    } else {
      return {
        'success': false,
        'message': jsonDecode(response.body)['message'] ?? 'Unknown error',
      };
    }
  }

  // Get all users
  Future<List<dynamic>?> getUsers() async {
    final url = Uri.parse('$baseUrl/get/users');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      print('Fetched users: $responseBody');

      return responseBody;
    } else {
      print('Error getting users: ${response.statusCode} ${response.body}');
      return null;
    }
  }

  // Get user by ID
  Future<Map<String, dynamic>?> getUserById(int id) async {
    final url = Uri.parse('$baseUrl/get/users/$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print('Error getting user by ID: ${response.body}');
      return null;
    }
  }

  // Update user
  Future<Map<String, dynamic>> updateUser({
    required int id,
    required String email,
    required String username,
    String? password,
    required int roleId,
    required int locationId,
  }) async {
    final url = Uri.parse('$baseUrl/edit/users/$id');

    final Map<String, dynamic> body = {
      'email': email,
      'username': username,
      'roleId': roleId,
      'locationId': locationId,
    };

    if (password != null && password.isNotEmpty) {
      body['password'] = password;
    }

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return {'success': true, 'data': jsonDecode(response.body)};
    } else {
      return {
        'success': false,
        'message': jsonDecode(response.body)['message'] ?? 'Update failed'
      };
    }
  }

  // Delete user
  Future<Map<String, dynamic>> deleteUser(int id) async {
    final url = Uri.parse('$baseUrl/delete/users/$id');

    final response = await http.delete(url);

    if (response.statusCode == 200) {
      return {'success': true, 'message': jsonDecode(response.body)['message']};
    } else {
      return {
        'success': false,
        'message': jsonDecode(response.body)['message'] ?? 'Delete failed'
      };
    }
  }
}
