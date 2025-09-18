import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mse_02/Api/ApiUrls.dart';
import 'package:mse_02/Routes/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Helper/showTopSnackBar.dart';
import '../Models/loginResult.dart';

class AuthService {
  // Function to handle login API request
  Future<LoginResult> login({required String email, required String password, required BuildContext context}) async {
    // final url = Uri.parse('${ApiUrls.baseUrl}/auth/login');
    final url = Uri.parse('${ApiUrls.baseUrl}/auth/login');

    final body = jsonEncode({'email': email, 'password': password});

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: body,
      );
      print("✅ DEBUG: Login API Status Code = ${response.statusCode}");
      print("✅ DEBUG: Login API Headers = ${response.headers}");
      print("✅ DEBUG: Login API Response = ${response.body}");

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final token = responseData['token'];
        final user = responseData['user'];
        final roleId = user['role_id']?.toString() ?? '';
        final locationId = user['location_id']?.toString() ?? '';

        if (token != null && roleId.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken', token);
          await prefs.setString('email', user['email']);
          await prefs.setString('roleId', roleId);
          await prefs.setString('locationId', locationId);

          print("✅ DEBUG: role_id from API = $roleId");
          print("✅ DEBUG: location_id from API = $locationId");

          return LoginResult(success: true, roleId: roleId);
        } else {
          showTopMessage(context, 'Login failed: Missing token or role', isError: true);
          return LoginResult(success: false);
        }
      } else {
        final responseData = json.decode(response.body);
        showTopMessage(context, responseData['message'] ?? 'Login failed', isError: true);
        return LoginResult(success: false);
      }
    } catch (e) {
      showTopMessage(context, 'Connection error: $e', isError: true);
      return LoginResult(success: false);
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('authToken');
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    Get.offAllNamed(AppRoutes.home);
  }
}

// Check if user is already logged in
Future<bool> isLoggedIn() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.containsKey('authToken');
}

// Logout function
Future<void> logout(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('authToken');
  Get.offAllNamed(AppRoutes.home);
}
