
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constant.dart';
import 'auth_service.dart';

class CrudService {
  final AuthService _authService = AuthService();

  // Header untuk request yang membutuhkan login
  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();

    if (token == null) {
      throw Exception('Kamu belum login');
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Mengambil daftar target
  Future<List<dynamic>> getTargets() async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.targets}',
    );

    final response = await http.get(
      url,
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is List) return result;
      if (result['data'] is List) return result['data'];

      return [];
    }

    throw Exception('Gagal mengambil target: ${response.body}');
  }

  // Menambahkan target
  Future<dynamic> createTarget(String name) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.targets}',
    );

    final response = await http.post(
      url,
      headers: await _headers(),
      body: jsonEncode({
        'name': name,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal menambahkan target: ${response.body}');
  }

  // Mengubah target
  Future<dynamic> updateTarget(int id, String name) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.targets}/$id',
    );

    final response = await http.put(
      url,
      headers: await _headers(),
      body: jsonEncode({
        'name': name,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal mengubah target: ${response.body}');
  }

  // Menghapus target
  Future<void> deleteTarget(int id) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.targets}/$id',
    );

    final response = await http.delete(
      url,
      headers: await _headers(),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception('Gagal menghapus target: ${response.body}');
    }
  }


  // Mengambil daftar catatan membaca
  Future<List<dynamic>> getSurahLogs({int? targetId}) async {
    final uri = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.surahLogs}',
    );

    final url = targetId == null
        ? uri
        : uri.replace(
            queryParameters: {'target_id': targetId.toString()},
          );

    final response = await http.get(
      url,
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      if (result is List) return result;
      if (result['data'] is List) return result['data'];

      return [];
    }

    throw Exception('Gagal mengambil catatan: ${response.body}');
  }

  // Menambahkan catatan
  Future<dynamic> createSurahLog({
    required int targetId,
    required String title,
    String? notes,
    String? imageUrl,
    int? lastVerse,
    required String readingDate,
  }) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.surahLogs}',
    );

    final response = await http.post(
      url,
      headers: await _headers(),
      body: jsonEncode({
        'target_id': targetId,
        'title': title,
        'notes': notes,
        'image_url': imageUrl,
        'last_verse': lastVerse,
        'reading_date': readingDate,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal menambahkan catatan: ${response.body}');
  }

  // Mengubah catatan
  Future<dynamic> updateSurahLog({
    required int id,
    required int targetId,
    required String title,
    String? notes,
    String? imageUrl,
    int? lastVerse,
    required String readingDate,
  }) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.surahLogs}/$id',
    );

    final response = await http.put(
      url,
      headers: await _headers(),
      body: jsonEncode({
        'target_id': targetId,
        'title': title,
        'notes': notes,
        'image_url': imageUrl,
        'last_verse': lastVerse,
        'reading_date': readingDate,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal mengubah catatan: ${response.body}');
  }

  // Menghapus catatan
  Future<void> deleteSurahLog(int id) async {
    final url = Uri.parse(
      '${ApiConstant.baseUrlLaravel}${ApiConstant.surahLogs}/$id',
    );

    final response = await http.delete(
      url,
      headers: await _headers(),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception('Gagal menghapus catatan: ${response.body}');
    }
  }
}
