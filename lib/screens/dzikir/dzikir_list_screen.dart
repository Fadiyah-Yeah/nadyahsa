import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/dzikir_model.dart';
import '../../services/hive_service.dart';
import '../../widgets/impasto_card.dart';
import 'dzikir_tasbih_screen.dart';

/// Tab 3 (Level 2): Daftar bacaan Dzikir dalam folder berbentuk List Card.
/// Saat input dzikir baru, user langsung menetapkan target berapa kalinya (misal 33x / 100x).
class DzikirListScreen extends StatelessWidget {
  final String folderId;
  const DzikirListScreen({super.key, required this.folderId});

  void _showAddDzikirSheet(BuildContext context, DzikirFolderModel folder) {
    final titleCtrl = TextEditingController();
    final latinCtrl = TextEditingController();
    final arabicCtrl = TextEditingController();
    final artiCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cloudCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tambah Bacaan Dzikir',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Dzikir *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target Hitungan (Berapa kali) *',
                    hintText: 'Contoh: 33 atau 100',
                  ),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n <= 0) return 'Masukkan angka minimal 1';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: latinCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Teks Latin *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Teks latin wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: arabicCtrl,
                  maxLines: 2,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    labelText: 'Teks Arab (Opsional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: artiCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Arti (Opsional)',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lilacLavender,
                      foregroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        final newItem = DzikirItemModel(
                          id: const Uuid().v4(),
                          title: titleCtrl.text.trim(),
                          latinText: latinCtrl.text.trim(),
                          arabicText: arabicCtrl.text.trim().isEmpty
                              ? null
                              : arabicCtrl.text.trim(),
                          translation: artiCtrl.text.trim().isEmpty
                              ? null
                              : artiCtrl.text.trim(),
                          targetCount: int.parse(targetCtrl.text.trim()),
                          currentCount: 0,
                        );
                        folder.items = [...folder.items, newItem];
                        folder.save();
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text('Simpan Dzikir',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.dzikirBox.listenable(),
      builder: (context, Box<DzikirFolderModel> box, _) {
        final folder = box.get(folderId);
        if (folder == null) {
          return const Scaffold(body: Center(child: Text('Folder tidak ditemukan')));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(folder.name),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton.filledTonal(
                  onPressed: () => _showAddDzikirSheet(context, folder),
                  icon: const Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.lilacLavender.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ],
          ),
          body: folder.items.isEmpty
              ? const Center(
                  child: Text('Belum ada bacaan dzikir.\nTekan + untuk menambahkan.'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: folder.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final dzikir = folder.items[index];
                    final isReached = dzikir.currentCount >= dzikir.targetCount;

                    return ImpastoCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DzikirTasbihScreen(
                              folderId: folder.id,
                              initialIndex: index,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: isReached
                                  ? AppColors.coralPink.withValues(alpha: 0.35)
                                  : AppColors.lilacLavender.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dzikir.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  dzikir.latinText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isReached
                                  ? AppColors.coralPink.withValues(alpha: 0.28)
                                  : AppColors.cloudCream,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${dzikir.currentCount}/${dzikir.targetCount}x',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isReached
                                    ? AppColors.targetReachedCoral
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
