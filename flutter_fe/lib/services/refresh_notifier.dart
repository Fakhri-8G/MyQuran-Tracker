import 'package:flutter/foundation.dart';

// Sinyal sederhana agar halaman Koleksi tahu ada data baru
class RefreshNotifier {
  static final ValueNotifier<int> collection = ValueNotifier<int>(0);

  static void refreshCollection() {
    collection.value++;
  }
}