import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constant.dart';

class AuthService {
  // Menyimpan token login
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // Mengambil token login
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.register}',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      await saveToken(result['token']);
      return result;
    }

    throw Exception(result['message'] ?? 'Register gagal');
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.login}',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await saveToken(result['token']);
      return result;
    }

    throw Exception(result['message'] ?? 'Login gagal');
  }

  // Mengambil data user yang sedang login
  Future<Map<String, dynamic>> getUser() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Token tidak ditemukan');
    }

    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.user}',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return result['user'] ?? result;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil data user');
  }

  // Logout
  Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      final url = Uri.parse(
        '${ApiConstant.baseUrlLaravel}${ApiConstant.logout}',
      );

      await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
