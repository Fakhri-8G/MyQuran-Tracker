import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/target.dart';
import '../models/surah_log.dart';
import '../models/surah.dart';
import '../services/crud_service.dart';
import '../services/public_api_service.dart';
import '../services/refresh_notifier.dart';
import '../widgets/diamond_number.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  final CrudService _crudService = CrudService();
  final PublicApiService _publicApiService = PublicApiService();

  static const Color fieldColor = Color(0xFFF3F4F6);

  late Future<List<Target>> _targetsFuture;
  late Future<List<SurahLog>> _logsFuture;
  late Future<List<Surah>> _surahsFuture;

  int? _selectedFilter;

    @override
    void initState() {
      super.initState();

      _loadData();
      _surahsFuture = _loadSurahs();

      RefreshNotifier.collection.addListener(_onExternalRefresh);
    }

  @override
  void dispose() {
    RefreshNotifier.collection.removeListener(_onExternalRefresh);
    super.dispose();
  }

  // Dipanggil saat halaman lain menambah data koleksi
  void _onExternalRefresh() {
    if (!mounted) return;
    _refreshData();
  }

  void _loadData() {
    _targetsFuture = _crudService.getTargets().then(
      (data) => data.map((item) => Target.fromJson(item)).toList(),
    );

    _logsFuture = _crudService
        .getSurahLogs(targetId: _selectedFilter)
        .then(
          (data) => data.map((item) => SurahLog.fromJson(item)).toList(),
        );
  }

  void _refreshData() {
    setState(() {
      _loadData();
    });
  }

  String formatDate(String date) {
    final dateOnly = date.length >= 10 ? date.substring(0, 10) : date;
    final parsedDate = DateTime.parse(dateOnly);

    final day = parsedDate.day.toString().padLeft(2, '0');
    final month = parsedDate.month.toString().padLeft(2, '0');
    final year = parsedDate.year;

    return '$day-$month-$year';
  }

  String _getTargetName(int targetId, List<Target> targets) {
    final target = targets.where((item) => item.id == targetId);

    if (target.isEmpty) {
      return 'Target tidak ditemukan';
    }

    return target.first.name;
  }

  // =========================
  // Mengambil data surah
  // =========================

  Future<List<Surah>> _loadSurahs() async {
    final data = await _publicApiService.getAllSurat();

    return data.map((item) {
      return Surah.fromJson(item as Map<String, dynamic>);
    }).toList();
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
      fillColor: fieldColor,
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
  // TAMBAH DAN EDIT CATATAN
  // =========================

  Future<void> _showLogDialog({SurahLog? log}) async {
    final notesController = TextEditingController(
      text: log?.notes ?? '',
    );

    final verseController = TextEditingController(
      text: log?.lastVerse?.toString() ?? '',
    );

    final imageController = TextEditingController(
      text: log?.imageUrl ?? '',
    );

    int? selectedTargetId = log?.targetId;

    DateTime selectedDate = log != null
        ? DateTime.parse(log.readingDate)
        : DateTime.now();

    Surah? selectedSurah;

    try {
      final targets = await _targetsFuture;
      final surahs = await _surahsFuture;

      if (!mounted) return;

      if (targets.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Buat target terlebih dahulu.'),
          ),
        );
        return;
      }

      if (surahs.isEmpty) {
        throw Exception('Daftar surah kosong');
      }

      // Memilih surah sebelumnya ketika sedang mengedit
      if (log != null) {
        for (final surah in surahs) {
          if (surah.namaLatin.toLowerCase() ==
              log.title.toLowerCase()) {
            selectedSurah = surah;
            break;
          }
        }
      }

      if (selectedTargetId == null ||
          !targets.any((item) => item.id == selectedTargetId)) {
        selectedTargetId = targets.first.id;
      }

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
                title: Text(
                  log == null ? 'Tambah Catatan' : 'Edit Catatan',
                  style: const TextStyle(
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

                          DropdownButtonFormField<Surah>(
                            initialValue: selectedSurah,
                            isExpanded: true,
                            decoration: _dialogDecoration(
                              label: 'Pilih Surah',
                              icon: Icons.menu_book,
                            ),
                            items: surahs.map((surah) {
                              return DropdownMenuItem<Surah>(
                                value: surah,
                                child: Text(
                                  '${surah.nomor}. ${surah.namaLatin}',
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedSurah = value;
                                verseController.clear();
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Silakan pilih surah';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: verseController,
                            keyboardType: TextInputType.number,
                            decoration: _dialogDecoration(
                              label: 'Ayat Terakhir',
                              hint: 'Contoh: 7',
                              icon: Icons.format_list_numbered,
                              helper: selectedSurah == null
                                  ? 'Pilih surah terlebih dahulu'
                                  : 'Jumlah ayat maksimal: ${selectedSurah!.jumlahAyat}',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }

                              final verse = int.tryParse(value.trim());

                              if (verse == null || verse < 1) {
                                return 'Masukkan nomor ayat yang valid';
                              }

                              if (selectedSurah == null) {
                                return 'Pilih surah terlebih dahulu';
                              }

                              if (verse > selectedSurah!.jumlahAyat) {
                                return 'Maksimal ${selectedSurah!.jumlahAyat} ayat';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: notesController,
                            maxLines: 3,
                            decoration: _dialogDecoration(
                              label: 'Catatan',
                              hint: 'Tulis perkembangan membaca...',
                              icon: Icons.notes,
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: imageController,
                            decoration: _dialogDecoration(
                              label: 'URL Gambar (Opsional)',
                              icon: Icons.image_outlined,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Material(
                            color: fieldColor,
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

      final imageUrl = imageController.text.trim();

      final data = {
        'targetId': selectedTargetId!,
        'title': selectedSurah!.namaLatin,
        'notes': notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
        'imageUrl': imageUrl.isEmpty ? null : imageUrl,
        'lastVerse': lastVerse,
        'readingDate': dateString,
      };

      if (log == null) {
        await _crudService.createSurahLog(
          targetId: data['targetId'] as int,
          title: data['title'] as String,
          notes: data['notes'] as String?,
          imageUrl: data['imageUrl'] as String?,
          lastVerse: data['lastVerse'] as int?,
          readingDate: data['readingDate'] as String,
        );
      } else {
        await _crudService.updateSurahLog(
          id: log.id,
          targetId: data['targetId'] as int,
          title: data['title'] as String,
          notes: data['notes'] as String?,
          imageUrl: data['imageUrl'] as String?,
          lastVerse: data['lastVerse'] as int?,
          readingDate: data['readingDate'] as String,
        );
      }

      if (!mounted) return;

      _refreshData();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            log == null
                ? 'Catatan berhasil ditambahkan'
                : 'Catatan berhasil diperbarui',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      notesController.dispose();
      verseController.dispose();
      imageController.dispose();
    }
  }

    // =========================
  // PREVIEW GAMBAR PENUH
  // =========================

  void _showImagePreview(String url) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 200,
                      child: Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: 'Tutup',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================
  // HAPUS CATATAN
  // =========================

  Future<void> _deleteLog(SurahLog log) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Hapus Catatan'),
          content: Text('Hapus catatan ${log.title}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.textGrey),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _crudService.deleteSurahLog(log.id);

      if (!mounted) return;

      _refreshData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan berhasil dihapus'),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus catatan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================
  // HEADER
  // =========================

  Widget _buildHeader(int totalLogs) {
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
                      Icons.auto_stories,
                      color: Colors.white70,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Catat perjalananmu',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Koleksi Bacaan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 1,
                  width: 150,
                  color: Colors.white38,
                ),
                const SizedBox(height: 8),
                Text(
                  '$totalLogs Catatan Tersimpan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.bookmark_added_rounded,
            size: 64,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }

  // =========================
  // FILTER TARGET
  // =========================

  Widget _buildFilter(List<Target> targets) {
    return DropdownButtonFormField<int?>(
      initialValue: _selectedFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Filter Berdasarkan Target',
        labelStyle: const TextStyle(color: AppColors.textGrey),
        prefixIcon: const Icon(
          Icons.filter_list,
          color: AppColors.primary,
        ),
        filled: true,
        fillColor: fieldColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Semua Target'),
        ),
        ...targets.map((target) {
          return DropdownMenuItem<int?>(
            value: target.id,
            child: Text(target.name),
          );
        }),
      ],
      onChanged: (value) {
        setState(() {
          _selectedFilter = value;
          _logsFuture = _crudService
              .getSurahLogs(targetId: _selectedFilter)
              .then(
                (data) => data
                    .map((item) => SurahLog.fromJson(item))
                    .toList(),
              );
        });
      },
    );
  }

  // =========================
  // BARIS CATATAN
  // =========================

  Widget _buildLogItem(
    SurahLog log,
    int index,
    List<Target> targets,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DiamondNumber(number: index + 1),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _getTargetName(log.targetId, targets),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                color: Colors.white,
                surfaceTintColor: Colors.transparent,
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textGrey,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showLogDialog(log: log);
                  } else if (value == 'delete') {
                    _deleteLog(log);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 19,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Hapus',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Info ayat dan tanggal (sejajar dengan teks judul)
          Padding(
            padding: const EdgeInsets.only(left: 56),
            child: Row(
              children: [
                const Icon(
                  Icons.format_list_numbered,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Ayat terakhir: ${log.lastVerse ?? '-'}',
                  style: const TextStyle(fontSize: 12),
                ),
                const Spacer(),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  formatDate(log.readingDate),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),

          if (log.notes != null && log.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(left: 56),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.notes,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      log.notes!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (log.imageUrl != null && log.imageUrl!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 56),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _showImagePreview(log.imageUrl!.trim()),
                  icon: const Icon(
                    Icons.image_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Lihat Gambar',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================
  // TAMPILAN KOSONG
  // =========================

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 45),
        Icon(
          Icons.menu_book_outlined,
          size: 75,
          color: AppColors.primaryLight.withValues(alpha: 0.8),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Belum Ada Catatan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              'Mulai catat perjalanan membaca Al-Qur’an kamu dengan menekan tombol tambah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Koleksi Saya'),
      ),
      body: FutureBuilder<List<Target>>(
        future: _targetsFuture,
        builder: (context, targetSnapshot) {
          if (targetSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (targetSnapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal mengambil data target.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final targets = targetSnapshot.data ?? [];

          return FutureBuilder<List<SurahLog>>(
            future: _logsFuture,
            builder: (context, logSnapshot) {
              if (logSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                );
              }

              if (logSnapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 45,
                      ),
                      const SizedBox(height: 12),
                      const Text('Gagal mengambil catatan.'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _refreshData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                );
              }

              final logs = logSnapshot.data ?? [];

              return Column(
                children: [
                  _buildHeader(logs.length),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: _buildFilter(targets),
                  ),

                  Expanded(
                    child: logs.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: () async {
                              _refreshData();
                              await _logsFuture;
                            },
                            child: ListView.separated(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                100,
                              ),
                              itemCount: logs.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(
                                height: 1,
                                color: AppColors.divider,
                              ),
                              itemBuilder: (context, index) {
                                return _buildLogItem(
                                  logs[index],
                                  index,
                                  targets,
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'collectionFab',
        onPressed: () => _showLogDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Catatan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}