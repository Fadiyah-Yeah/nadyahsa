import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/doa_model.dart';
import '../../services/hive_service.dart';
import '../../widgets/impasto_card.dart';

/// Tab 2 (Level 3): Pembaca Doa model Slide Horizontal (PageView).
/// Swipe kanan -> ke card berikutnya, Swipe kiri -> ke card sebelumnya.
class DoaSlideScreen extends StatefulWidget {
  final String folderId;
  final int initialIndex;

  const DoaSlideScreen({
    super.key,
    required this.folderId,
    required this.initialIndex,
  });

  @override
  State<DoaSlideScreen> createState() => _DoaSlideScreenState();
}

class _DoaSlideScreenState extends State<DoaSlideScreen> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(
      initialPage: widget.initialIndex,
      viewportFraction: 0.90, // Menampilkan tepi kartu sebelah agar intuitif di-swipe
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.doaBox.listenable(),
      builder: (context, Box<DoaFolderModel> box, _) {
        final folder = box.get(widget.folderId);
        if (folder == null || folder.items.isEmpty) {
          return const Scaffold(body: Center(child: Text('Tidak ada doa')));
        }

        final items = folder.items;
        final safeIndex = _currentIndex.clamp(0, items.length - 1);

        return Scaffold(
          appBar: AppBar(
            title: Text(folder.name),
            actions: [
              // Indikator posisi slide (misal: 1 / 5)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.buttercreamYellow.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${safeIndex + 1} / ${items.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: items.length,
                  onPageChanged: (idx) => setState(() => _currentIndex = idx),
                  itemBuilder: (context, index) {
                    final doa = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 16),
                      child: ImpastoCard(
                        padding: const EdgeInsets.all(24),
                        borderRadius: 28,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    doa.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: AppColors.textSecondary),
                                  onPressed: () {
                                    folder.items.removeAt(index);
                                    folder.save();
                                    if (folder.items.isEmpty && mounted) {
                                      Navigator.pop(context);
                                    }
                                  },
                                ),
                              ],
                            ),
                            const Divider(height: 24, color: AppColors.borderSoft),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Teks Arab (Opsional - hanya tampil jika diisi)
                                    if (doa.arabicText != null &&
                                        doa.arabicText!.isNotEmpty) ...[
                                      Text(
                                        doa.arabicText!,
                                        textAlign: TextAlign.right,
                                        textDirection: TextDirection.rtl,
                                        style: AppTheme.arabicTextStyle(fontSize: 28),
                                      ),
                                      const SizedBox(height: 20),
                                    ],
                                    // Teks Latin (Wajib)
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppColors.cloudCream,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        doa.latinText,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 1.6,
                                          fontWeight: FontWeight.w600,
                                          fontStyle: FontStyle.italic,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    // Arti (Opsional - hanya tampil jika diisi)
                                    if (doa.translation != null &&
                                        doa.translation!.isNotEmpty) ...[
                                      const SizedBox(height: 18),
                                      const Text(
                                        'Artinya:',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        doa.translation!,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          height: 1.6,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text(
                  '← Geser kanan atau kiri untuk pindah doa →',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
