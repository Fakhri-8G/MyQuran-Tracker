import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_constant.dart';

class PublicApiService {
  // Mengambil daftar seluruh surah
  Future<List<dynamic>> getAllSurat() async {
    final url = Uri.parse(
      '${ApiConstant.publicApiUrl}${ApiConstant.publicSurat}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      return result['data'];
    } else {
      throw Exception('Gagal mengambil daftar surah');
    }
  }

  // Mengambil detail surah berdasarkan nomor
  Future<Map<String, dynamic>> getSuratDetail(int nomor) async {
    final url = Uri.parse(
      '${ApiConstant.publicApiUrl}'
      '${ApiConstant.publicSuratDetail(nomor)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      return result['data'];
    } else {
      throw Exception('Gagal mengambil detail surah');
    }
  }
}
