import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../widgets/diamond_number.dart';
import '../models/surah.dart';
import '../services/public_api_service.dart';
import '../routes/app_routing.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final PublicApiService _apiService = PublicApiService();

  late Future<List<Surah>> _suratFuture;

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _suratFuture = getSurat();
  }

  Future<List<Surah>> getSurat() async {
    final data = await _apiService.getAllSurat();

    return data.map((item) => Surah.fromJson(item)).toList();
  }

  // Banner atas (gaya "Last Read" pada desain)
  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.primaryLight,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.waving_hand_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Assalamu’alaikum, Sobat Quran',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Mari Jelajahi Al-Qur’an',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 1,
                  width: 240,
                  color: Colors.white38,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Temukan surah dan lihat detailnya',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.menu_book_rounded,
            size: 70,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }

  // Kolom pencarian
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Cari nama atau nomor surah...',
          hintStyle: const TextStyle(
            color: AppColors.textGrey,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.primary,
          ),
          filled: true,
          fillColor: const Color(0xFFF3F4F6),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // Satu baris surah
  Widget _buildSurahItem(Surah item) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRouting.exploreDetail,
          arguments: item.nomor,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            DiamondNumber(number: item.nomor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.namaLatin,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.arti} • ${item.jumlahAyat} Ayat',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item.nama,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 26,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('MyQuran Tracker'),
      ),
      body: FutureBuilder<List<Surah>>(
        future: _suratFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat daftar surah'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _suratFuture = getSurat();
                      });
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final surat = snapshot.data ?? [];

          final filteredSurat = surat.where((item) {
            final query = _searchQuery.toLowerCase();

            return item.namaLatin.toLowerCase().contains(query) ||
                item.arti.toLowerCase().contains(query) ||
                item.nomor.toString().contains(query);
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBanner(),
              _buildSearchField(),
              Expanded(
                child: filteredSurat.isEmpty
                    ? const Center(
                        child: Text('Surah tidak ditemukan'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredSurat.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          color: AppColors.divider,
                        ),
                        itemBuilder: (context, index) {
                          return _buildSurahItem(filteredSurat[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}