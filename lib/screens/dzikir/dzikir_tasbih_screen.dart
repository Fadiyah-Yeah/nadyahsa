import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/dzikir_model.dart';
import '../../services/hive_service.dart';
import '../../widgets/impasto_card.dart';

/// Tab 3 (Level 3): Halaman Baca Dzikir + Tasbih Digital Terintegrasi.
/// - Atas: Tombol panah kiri (<) & kanan (>) untuk pindah ke dzikir sebelum/berikutnya.
/// - Tengah: Kartu teks bacaan dzikir (Arab, Latin, Arti).
/// - Bawah: Angka hitungan tasbih + tombol Plus (+) besar.
///   Jika hitungan mencapai/melewati targetCount, warna angka otomatis berubah!
class DzikirTasbihScreen extends StatefulWidget {
  final String folderId;
  final int initialIndex;

  const DzikirTasbihScreen({
    super.key,
    required this.folderId,
    required this.initialIndex,
  });

  @override
  State<DzikirTasbihScreen> createState() => _DzikirTasbihScreenState();
}

class _DzikirTasbihScreenState extends State<DzikirTasbihScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _incrementTasbih(DzikirFolderModel folder, DzikirItemModel item) {
    final willReachTarget = (item.currentCount + 1) == item.targetCount;
    item.currentCount += 1;
    folder.save(); // Simpan otomatis progres hitungan ke Hive

    // Getaran berbeda saat tepat mencapai target vs klik biasa
    if (willReachTarget) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _resetTasbih(DzikirFolderModel folder, DzikirItemModel item) {
    item.currentCount = 0;
    folder.save();
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.dzikirBox.listenable(),
      builder: (context, Box<DzikirFolderModel> box, _) {
        final folder = box.get(widget.folderId);
        if (folder == null || folder.items.isEmpty) {
          return const Scaffold(body: Center(child: Text('Dzikir tidak ditemukan')));
        }

        final safeIndex = _currentIndex.clamp(0, folder.items.length - 1);
        final item = folder.items[safeIndex];
        final bool isTargetReached = item.currentCount >= item.targetCount;

        return Scaffold(
          appBar: AppBar(
            title: Text(folder.name),
            actions: [
              // Navigasi Panah Kiri & Kanan di bagian atas untuk pindah dzikir
              IconButton(
                onPressed: safeIndex > 0
                    ? () => setState(() => _currentIndex = safeIndex - 1)
                    : null,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                tooltip: 'Dzikir Sebelumnya',
              ),
              Center(
                child: Text(
                  '${safeIndex + 1}/${folder.items.length}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: safeIndex < folder.items.length - 1
                    ? () => setState(() => _currentIndex = safeIndex + 1)
                    : null,
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                tooltip: 'Dzikir Berikutnya',
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              children: [
                // Bagian Atas: Teks Bacaan Dzikir
                Expanded(
                  flex: 5,
                  child: ImpastoCard(
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.buttercreamYellow
                                      .withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Target: ${item.targetCount}x',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20, color: AppColors.borderSoft),
                          if (item.arabicText != null &&
                              item.arabicText!.isNotEmpty) ...[
                            Text(
                              item.arabicText!,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: AppTheme.arabicTextStyle(fontSize: 27),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            item.latinText,
                            style: const TextStyle(
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (item.translation != null &&
                              item.translation!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              item.translation!,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Bagian Bawah: Counter Angka Tasbih + Tombol Plus (+) Besar
                Expanded(
                  flex: 5,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Angka Tasbih: Berubah warna otomatis saat >= targetCount!
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.w800,
                          color: isTargetReached
                              ? AppColors.targetReachedCoral
                              : AppColors.textPrimary,
                        ),
                        child: Text('${item.currentCount}'),
                      ),
                      Text(
                        isTargetReached
                            ? 'Target ${item.targetCount}x tercapai! Lanjutkan sesukamu ✨'
                            : 'dari target ${item.targetCount}x',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isTargetReached
                              ? AppColors.targetReachedCoral
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Tombol Plus (+) Utama bertekstur Impasto Coral
                      GestureDetector(
                        onTap: () => _incrementTasbih(folder, item),
                        child: Container(
                          width: 118,
                          height: 118,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: AssetImage(
                                  'assets/icons/tasbih_impasto_btn.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.add_rounded,
                              size: 52,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: () => _resetTasbih(folder, item),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Reset Hitungan'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
