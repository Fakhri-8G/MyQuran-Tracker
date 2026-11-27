class ApiConstant {
  // Base URL Laravel
  static const String baseUrlLaravel =
      'http://127.0.0.1:8000/api';

  // Base URL EQuran
  static const String publicApiUrl =
      'https://equran.id/api/v2';

  // Endpoint Authentication
  static const String register = '/register';
  static const String login = '/login';
  static const String user = '/user';
  static const String logout = '/logout';

  // Endpoint Targets
  static const String targets = '/targets';

  // Endpoint Surah Logs
  static const String surahLogs = '/surah-logs';

  // Endpoint daftar surah
  static const String publicSurat = '/surat';

  // Endpoint detail surah
  static String publicSuratDetail(int nomor) {
    return '/surat/$nomor';
  }
}
