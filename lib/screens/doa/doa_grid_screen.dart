import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nadyasa/core/constants/app_colors.dart';
import 'package:nadyasa/models/doa_model.dart';
import 'package:nadyasa/screens/doa/doa_slide_screen.dart';
import 'package:nadyasa/widgets/impasto_card.dart';

class DoaGridScreen extends StatelessWidget {
  final String folderId;

  const DoaGridScreen({super.key, required this.folderId});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<DoaFolderModel>('doa_folders_box');

    return ValueListenableBuilder<Box<DoaFolderModel>>(
      valueListenable: box.listenable(keys: [folderId]),
      builder: (context, folderBox, _) {
        final folder = folderBox.get(folderId);

        if (folder == null) {
          return Scaffold(
            backgroundColor: AppColors.cloudCream,
            appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
            body: const Center(child: Text('Folder tidak ditemukan')),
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
            onPressed: () => _showDoaFormSheet(context, folder),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tambah Doa',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: items.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada doa di folder ini.\nKetuk "+ Tambah Doa" di bawah.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final doa = items[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DoaSlideScreen(
                              folderId: folder.id,
                              initialIndex: index,
                            ),
                          ),
                        );
                      },
                      child: ImpastoCard(
                        textureAsset: texturePath,
                        borderRadius: 22,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '#${index + 1}',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 28,
                                  width: 28,
                                  child: PopupMenuButton<String>(
                                    padding: EdgeInsets.zero,
                                    iconSize: 18,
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
                                        _showDoaFormSheet(
                                          context,
                                          folder,
                                          existingDoa: doa,
                                          index: index,
                                        );
                                      } else if (value == 'delete') {
                                        _confirmDeleteDoa(
                                          context,
                                          folder,
                                          index,
                                          doa.title,
                                        );
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.edit_rounded,
                                              size: 18,
                                              color: AppColors.textPrimary,
                                            ),
                                            SizedBox(width: 8),
                                            Text('Edit Doa'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color:
                                                  AppColors.targetReachedCoral,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Hapus',
                                              style: TextStyle(
                                                color: AppColors
                                                    .targetReachedCoral,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              doa.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            const Spacer(),
                            if ((doa.arabicText ?? '').isNotEmpty)
                              Text(
                                doa.arabicText!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Flexible(
                              child: Text(
                                (doa.translation ?? '').isNotEmpty
                                    ? doa.translation!
                                    : doa.latinText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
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

  void _showDoaFormSheet(
    BuildContext context,
    DoaFolderModel folder, {
    DoaItemModel? existingDoa,
    int? index,
  }) {
    final isEdit = existingDoa != null && index != null;
    final titleCtrl = TextEditingController(text: existingDoa?.title ?? '');
    final arabicCtrl = TextEditingController(
      text: existingDoa?.arabicText ?? '',
    );
    final latinCtrl = TextEditingController(text: existingDoa?.latinText ?? '');
    final transCtrl = TextEditingController(
      text: existingDoa?.translation ?? '',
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
                  isEdit ? 'Edit Doa' : 'Tambah Doa Baru',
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
                    labelText: 'Judul Doa *',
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
                  maxLines: 3,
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
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Arti / Terjemahan (Opsional)',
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

                    final newDoa = DoaItemModel(
                      id:
                          existingDoa?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      arabicText: arabicCtrl.text.trim().isEmpty
                          ? null
                          : arabicCtrl.text.trim(),
                      latinText: latinCtrl.text.trim(),
                      translation: transCtrl.text.trim().isEmpty
                          ? null
                          : transCtrl.text.trim(),
                    );

                    final updatedItems = List<DoaItemModel>.from(folder.items);
                    if (isEdit) {
                      updatedItems[index] = newDoa;
                    } else {
                      updatedItems.add(newDoa);
                    }

                    folder.items = updatedItems;
                    await folder.save();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Simpan Doa',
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

  void _confirmDeleteDoa(
    BuildContext context,
    DoaFolderModel folder,
    int index,
    String title,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Doa?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Doa "$title" akan dihapus dari folder ini.',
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
              final updatedItems = List<DoaItemModel>.from(folder.items)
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
