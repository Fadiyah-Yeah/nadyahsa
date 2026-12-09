import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/dzikir_model.dart';
import '../../services/hive_service.dart';
import '../../widgets/impasto_card.dart';
import 'dzikir_list_screen.dart';

/// Tab 3 (Level 1): Daftar Folder Dzikir berbentuk Grid 2 Kolom.
class DzikirFoldersScreen extends StatelessWidget { 
  const DzikirFoldersScreen({super.key});

  void _showAddFolderDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedHex = AppColors.folderThemes[2]['hex'] as String;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: AppColors.cloudCream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Buat Folder Dzikir'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Misal: Dzikir Pagi & Petang',
                ),
              ),
              const SizedBox(height: 16),
              const Text('Pilih Warna Pastel:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: AppColors.folderThemes.map((theme) {
                  final hex = theme['hex'] as String;
                  final color = theme['color'] as Color;
                  final isSelected = selectedHex == hex;
                  return GestureDetector(
                    onTap: () => setStateDialog(() => selectedHex = hex),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.textPrimary
                              : Colors.white,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lilacLavender,
                foregroundColor: AppColors.textPrimary,
              ),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  final folder = DzikirFolderModel(
                    id: const Uuid().v4(),
                    name: name,
                    colorHex: selectedHex,
                    items: [],
                  );
                  HiveService.dzikirBox.put(folder.id, folder);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Buat'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Folder Dzikir'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              onPressed: () => _showAddFolderDialog(context),
              icon: const Icon(Icons.create_new_folder_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.lilacLavender.withValues(alpha: 0.45),
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.dzikirBox.listenable(),
        builder: (context, Box<DzikirFolderModel> box, _) {
          final folders = box.values.toList();
          if (folders.isEmpty) {
            return const Center(
              child: Text('Belum ada folder dzikir.\nTekan ikon folder + di kanan atas.'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
            ),
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              final baseColor = AppColors.colorFromHex(folder.colorHex);
              final texture = AppColors.textureForHex(folder.colorHex);

              return ImpastoCard(
                backgroundColor: baseColor.withValues(alpha: 0.55),
                textureAsset: texture,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DzikirListScreen(folderId: folder.id),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.toll_rounded,
                              color: AppColors.textPrimary, size: 24),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, size: 20),
                          onSelected: (val) {
                            if (val == 'delete') folder.delete();
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus Folder'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      folder.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${folder.items.length} Bacaan',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
