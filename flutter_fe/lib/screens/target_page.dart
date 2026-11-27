import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/target.dart';
import '../services/crud_service.dart';
import '../widgets/diamond_number.dart';

class TargetPage extends StatefulWidget {
  const TargetPage({super.key});

  @override
  State<TargetPage> createState() => _TargetPageState();
}

class _TargetPageState extends State<TargetPage> {
  final CrudService _crudService = CrudService();

  late Future<List<Target>> _targetsFuture;

  @override
  void initState() {
    super.initState();
    _loadTargets();
  }

  void _loadTargets() {
    _targetsFuture = _crudService.getTargets().then(
      (data) => data.map((item) => Target.fromJson(item)).toList(),
    );
  }

  void _refreshTargets() {
    setState(() {
      _loadTargets();
    });
  }

  Future<void> _showTargetDialog({Target? target}) async {
    final controller = TextEditingController(
      text: target?.name ?? '',
    );

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            target == null ? 'Tambah Target' : 'Edit Target',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nama Target',
              hintText: 'Contoh: Hafalan',
              prefixIcon: const Icon(
                Icons.flag_outlined,
                color: AppColors.primary,
              ),
              filled: true,
              fillColor: const Color(0xFFF3F4F6),
              border: OutlineInputBorder(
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
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.textGrey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    try {
      if (target == null) {
        await _crudService.createTarget(name);
      } else {
        await _crudService.updateTarget(target.id, name);
      }

      if (!mounted) return;

      _refreshTargets();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            target == null
                ? 'Target berhasil ditambahkan'
                : 'Target berhasil diperbarui',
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
    }
  }

  Future<void> _deleteTarget(Target target) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Hapus Target'),
          content: Text(
            'Apakah kamu yakin ingin menghapus target "${target.name}"?',
          ),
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
      await _crudService.deleteTarget(target.id);

      if (!mounted) return;

      _refreshTargets();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Target berhasil dihapus'),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus target: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Banner atas
  Widget _buildHeader(int totalTarget) {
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
                      Icons.eco_outlined,
                      color: Colors.white70,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Kelola Aktivitasmu',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Target Ibadah Saya',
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
                  '$totalTarget Target Aktif',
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
            Icons.flag_rounded,
            size: 64,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }

  // Satu baris target (tanpa Card, gaya daftar seperti Explore)
    // Satu baris target (tanpa Card, gaya daftar seperti Explore)
  Widget _buildTargetItem(Target target, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          DiamondNumber(number: index + 1),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              target.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit target',
            onPressed: () => _showTargetDialog(target: target),
            icon: const Icon(
              Icons.edit_outlined,
              color: AppColors.primary,
            ),
          ),
          IconButton(
            tooltip: 'Hapus target',
            onPressed: () => _deleteTarget(target),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flag_outlined,
              size: 70,
              color: AppColors.primaryLight.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Target',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Yuk, buat target pertamamu untuk memulai perjalanan membaca Al-Qur’an.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => _showTargetDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Target'),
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
        title: const Text('Target Saya'),
      ),
      body: FutureBuilder<List<Target>>(
        future: _targetsFuture,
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal mengambil data target'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refreshTargets,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final targets = snapshot.data ?? [];

          return Column(
            children: [
              _buildHeader(targets.length),
              Expanded(
                child: targets.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () async {
                          final future = _crudService.getTargets().then(
                            (data) => data
                                .map((item) => Target.fromJson(item))
                                .toList(),
                          );

                          setState(() {
                            _targetsFuture = future;
                          });

                          await future;
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                          itemCount: targets.length,
                          separatorBuilder: (context, index) => const Divider(
                            height: 1,
                            color: AppColors.divider,
                          ),
                          itemBuilder: (context, index) {
                            return _buildTargetItem(targets[index], index);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'targetFab',
        onPressed: () => _showTargetDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Target'),
      ),
    );
  }
}