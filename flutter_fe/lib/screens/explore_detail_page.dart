import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/target.dart';
import '../services/crud_service.dart';
import '../services/public_api_service.dart';
import '../services/refresh_notifier.dart';
import '../widgets/diamond_number.dart';

class ExploreDetailPage extends StatefulWidget {
  final int nomor;

  const ExploreDetailPage({
    super.key,
    required this.nomor,
  });

  @override
  State<ExploreDetailPage> createState() =>
      _ExploreDetailPageState();
}

class _ExploreDetailPageState extends State<ExploreDetailPage> {
  final PublicApiService _apiService = PublicApiService();
  final CrudService _crudService = CrudService();

  late Future<Map<String, dynamic>> _detailFuture;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _detailFuture = _apiService.getSuratDetail(widget.nomor);
  }

  // =========================
  // STYLE INPUT DIALOG
  // =========================

  InputDecoration _dialogDecoration({
    required String label,
    required IconData icon,
    String? hint,
    String? helper,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: const Color(0xFFF3F4F6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  // =========================
  // SIMPAN KE KOLEKSI
  // =========================

  Future<void> _saveToCollection(Map<String, dynamic> detail) async {
    final title = (detail['namaLatin'] ?? '').toString();
    final totalAyat = (detail['jumlahAyat'] as num?)?.toInt() ?? 0;

    final verseController = TextEditingController();
    final notesController = TextEditingController();

    DateTime selectedDate = DateTime.now();

    try {
      setState(() {
        _isSaving = true;
      });

      // Mengambil daftar target (Tabel 1) milik user yang sedang login
      final targetData = await _crudService.getTargets();
      final targets =
          targetData.map((item) => Target.fromJson(item)).toList();

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      if (targets.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Buat target terlebih dahulu di tab Target.',
            ),
          ),
        );
        return;
      }

      int? selectedTargetId = targets.first.id;

      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final formKey = GlobalKey<FormState>();

          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text(
                  'Simpan ke Koleksi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                content: SizedBox(
                  width: 400,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Surah yang akan disimpan (tidak bisa diubah)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.menu_book,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${widget.nomor}. $title',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Pilihan kategori dari Tabel 1 (targets)
                          DropdownButtonFormField<int>(
                            initialValue: selectedTargetId,
                            isExpanded: true,
                            decoration: _dialogDecoration(
                              label: 'Pilih Target',
                              icon: Icons.flag_outlined,
                            ),
                            items: targets.map((target) {
                              return DropdownMenuItem<int>(
                                value: target.id,
                                child: Text(target.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedTargetId = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Pilih target terlebih dahulu';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: verseController,
                            keyboardType: TextInputType.number,
                            decoration: _dialogDecoration(
                              label: 'Ayat Terakhir (Opsional)',
                              hint: 'Contoh: 7',
                              icon: Icons.format_list_numbered,
                              helper: 'Jumlah ayat maksimal: $totalAyat',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }

                              final verse = int.tryParse(value.trim());

                              if (verse == null || verse < 1) {
                                return 'Masukkan nomor ayat yang valid';
                              }

                              if (verse > totalAyat) {
                                return 'Maksimal $totalAyat ayat';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: notesController,
                            maxLines: 3,
                            decoration: _dialogDecoration(
                              label: 'Catatan (Opsional)',
                              hint: 'Tulis perkembangan membaca...',
                              icon: Icons.notes,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Material(
                            color: const Color(0xFFF3F4F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: const Icon(
                                Icons.calendar_month,
                                color: AppColors.primary,
                              ),
                              title: const Text(
                                'Tanggal Membaca',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${selectedDate.day.toString().padLeft(2, '0')}/'
                                '${selectedDate.month.toString().padLeft(2, '0')}/'
                                '${selectedDate.year}',
                              ),
                              trailing: const Icon(
                                Icons.edit_calendar,
                                color: AppColors.primary,
                              ),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: dialogContext,
                                  initialDate: selectedDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2100),
                                );

                                if (picked != null) {
                                  setDialogState(() {
                                    selectedDate = picked;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(dialogContext, true);
                      }
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result != true || !mounted) return;

      final dateString =
          '${selectedDate.year}-'
          '${selectedDate.month.toString().padLeft(2, '0')}-'
          '${selectedDate.day.toString().padLeft(2, '0')}';

      final lastVerse = verseController.text.trim().isEmpty
          ? null
          : int.parse(verseController.text.trim());

      final notes = notesController.text.trim();

      setState(() {
        _isSaving = true;
      });

      // Menyimpan ke Tabel 2 (surah_logs) beserta target_id dari Tabel 1
      await _crudService.createSurahLog(
        targetId: selectedTargetId!,
        title: title,
        notes: notes.isEmpty ? null : notes,
        imageUrl: null,
        lastVerse: lastVerse,
        readingDate: dateString,
      );

      RefreshNotifier.refreshCollection();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil disimpan ke koleksi'),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      verseController.dispose();
      notesController.dispose();

      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // =========================
  // TAMPILAN
  // =========================

  // Banner nama surah (teks Arab + latin)
  Widget _buildHeader(Map<String, dynamic> detail) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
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
      child: Column(
        children: [
          Text(
            detail['nama'] ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Amiri',
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 1,
            width: 120,
            color: Colors.white38,
          ),
          const SizedBox(height: 10),
          Text(
            detail['namaLatin'] ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (detail['arti'] != null) ...[
            const SizedBox(height: 4),
            Text(
              detail['arti'].toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Satu baris informasi (tanpa Card, dipisah Divider)
  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tombol simpan di bagian bawah halaman
  Widget _buildSaveButton(Map<String, dynamic> detail) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.divider),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : () => _saveToCollection(detail),
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Icon(Icons.bookmark_add_outlined),
            label: const Text(
              'Simpan ke Koleksi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Surah'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detailFuture,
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
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Terjadi kesalahan: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _detailFuture =
                              _apiService.getSuratDetail(widget.nomor);
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final detail = snapshot.data!;

          final deskripsi = (detail['deskripsi'] ?? '-')
              .toString()
              .replaceAll(RegExp(r'<[^>]*>'), '');

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(detail),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),

                            _infoItem(
                              icon: Icons.format_list_numbered,
                              title: 'Jumlah Ayat',
                              value: '${detail['jumlahAyat']} ayat',
                            ),
                            const Divider(
                              height: 1,
                              color: AppColors.divider,
                            ),
                            _infoItem(
                              icon: Icons.place_outlined,
                              title: 'Tempat Turun',
                              value: detail['tempatTurun'] ?? '-',
                            ),

                            const SizedBox(height: 20),

                            Row(
                              children: [
                                DiamondNumber(number: widget.nomor),
                                const SizedBox(width: 12),
                                const Text(
                                  'Deskripsi Surah',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Text(
                              deskripsi,
                              textAlign: TextAlign.justify,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildSaveButton(detail),
            ],
          );
        },
      ),
    );
  }
}