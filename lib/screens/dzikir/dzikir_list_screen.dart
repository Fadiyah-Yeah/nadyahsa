import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nadyasa/core/constants/app_colors.dart';
import 'package:nadyasa/models/dzikir_model.dart';
import 'package:nadyasa/screens/dzikir/dzikir_tasbih_screen.dart';
import 'package:nadyasa/widgets/impasto_card.dart';

class DzikirListScreen extends StatelessWidget {
  final String folderId;

  const DzikirListScreen({
    super.key,
    required this.folderId,
  });

  @override
  Widget build(BuildContext context) {
    final box = Hive.box< DzikirFolderModel >('dzikir_folders_box');

    return ValueListenableBuilder< Box< DzikirFolderModel > >(
      valueListenable: box.listenable(keys: [folderId]),
      builder: (context, folderBox, _) {
        final folder = folderBox.get(folderId);

        if (folder == null) {
          return Scaffold(
            backgroundColor: AppColors.cloudCream,
            appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
            body: const Center(child: Text('Folder dzikir tidak ditemukan')),
          );
        }

        final accentColor = AppColors.colorFromHex(folder.colorHex);
        final texturePath = AppColors.textureForHex(folder.colorHex);
        final items = folder.items;

        return Scaffold(
          backgroundColor: AppColors.cloudCream,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              folder.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            centerTitle: true,
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: accentColor,
            foregroundColor: AppColors.textPrimary,
            elevation: 2,
            onPressed: () => _showDzikirFormSheet(context, folder),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tambah Dzikir',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: items.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada dzikir di folder ini.\nKetuk "+ Tambah Dzikir" di bawah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final dzikir = items[index];
                    return GestureDetector(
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
                      child: ImpastoCard(
                        textureAsset: texturePath,
                        borderRadius: 22,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          dzikir.title,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.cardWhite
                                              .withValues(alpha: 0.85),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Target ${dzikir.targetCount}x',
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if ((dzikir.arabicText ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      dzikir.arabicText!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textDirection: TextDirection.rtl,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                  if (dzikir.latinText.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      dzikir.latinText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            PopupMenuButton< String >(
                              iconSize: 20,
                              color: AppColors.cardWhite,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                color: AppColors.textPrimary,
                              ),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showDzikirFormSheet(
                                    context,
                                    folder,
                                    existingDzikir: dzikir,
                                    index: index,
                                  );
                                } else if (value == 'delete') {
                                  _confirmDeleteDzikir(
                                    context,
                                    folder,
                                    index,
                                    dzikir.title,
                                  );
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_rounded,
                                          size: 18,
                                          color: AppColors.textPrimary),
                                      SizedBox(width: 8),
                                      Text('Edit Dzikir'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          size: 18,
                                          color: AppColors.targetReachedCoral),
                                      SizedBox(width: 8),
                                      Text(
                                        'Hapus',
                                        style: TextStyle(
                                          color: AppColors.targetReachedCoral,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  void _showDzikirFormSheet(
    BuildContext context,
    DzikirFolderModel folder, {
    DzikirItemModel? existingDzikir,
    int? index,
  }) {
    final isEdit = existingDzikir != null && index != null;
    final titleCtrl =
        TextEditingController(text: existingDzikir?.title ?? '');
    final arabicCtrl =
        TextEditingController(text: existingDzikir?.arabicText ?? '');
    final latinCtrl =
        TextEditingController(text: existingDzikir?.latinText ?? '');
    final transCtrl =
        TextEditingController(text: existingDzikir?.translation ?? '');
    final targetCtrl = TextEditingController(
      text: (existingDzikir?.targetCount ?? 33).toString(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cloudCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'Edit Dzikir' : 'Tambah Dzikir Baru',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Dzikir *',
                    filled: true,
                    fillColor: AppColors.cardWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Target Hitungan Tasbih (misal: 33 / 100)',
                    filled: true,
                    fillColor: AppColors.cardWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: arabicCtrl,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Teks Arab (Opsional)',
                    filled: true,
                    fillColor: AppColors.cardWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: latinCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Bacaan Latin',
                    filled: true,
                    fillColor: AppColors.cardWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: transCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Arti / Keutamaan (Opsional)',
                    filled: true,
                    fillColor: AppColors.cardWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.colorFromHex(folder.colorHex),
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final parsedTarget =
                        int.tryParse(targetCtrl.text.trim()) ?? 33;

                    final newDzikir = DzikirItemModel(
                      id: existingDzikir?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      arabicText: arabicCtrl.text.trim().isEmpty
                          ? null
                          : arabicCtrl.text.trim(),
                      latinText: latinCtrl.text.trim(),
                      translation: transCtrl.text.trim().isEmpty
                          ? null
                          : transCtrl.text.trim(),
                      targetCount: parsedTarget > 0 ? parsedTarget : 33,
                      currentCount: existingDzikir?.currentCount ?? 0,
                    );

                    final updatedItems =
                        List< DzikirItemModel >.from(folder.items);
                    if (isEdit) {
                      updatedItems[index] = newDzikir;
                    } else {
                      updatedItems.add(newDzikir);
                    }

                    folder.items = updatedItems;
                    await folder.save();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Simpan Dzikir',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDeleteDzikir(
    BuildContext context,
    DzikirFolderModel folder,
    int index,
    String title,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Dzikir?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Dzikir "$title" akan dihapus dari folder ini.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              final updatedItems = List< DzikirItemModel >.from(folder.items)
                ..removeAt(index);
              folder.items = updatedItems;
              await folder.save();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: AppColors.targetReachedCoral,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}