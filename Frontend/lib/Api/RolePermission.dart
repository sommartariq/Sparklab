import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'ApiUrls.dart';

class RolePermissionService {
  final String baseUrl = "${ApiUrls.baseUrl}/role";

  Future<String> getCurrentUserRoleId() async {
    final prefs = await SharedPreferences.getInstance();
    final roleId = prefs.getString("roleId") ?? "";
    // print('Fetched roleId from SharedPreferences: $roleId');
    return roleId;
  }

  Future<List<String>> getAllowedOptions(String roleId) async {
    // print('Fetching permissions for roleId: $roleId');
    final url = Uri.parse('$baseUrl/permissions/$roleId');
    final response = await http.get(url);
    // print('Permission API status: ${response.statusCode}');
    // print('Permission API body: ${response.body}');

    if (response.statusCode == 200) {
      final permissionsMap =
          jsonDecode(response.body)['data'] as Map<String, dynamic>;

      final allowed = permissionsMap.entries
          .where((entry) => entry.value == true)
          .map((entry) => entry.key)
          .toList();

      // print('Allowed options: $allowed');
      return allowed;
    } else {
      throw Exception('Failed to load permissions');
    }
  }
}
