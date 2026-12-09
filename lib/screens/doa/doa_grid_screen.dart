import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../models/doa_model.dart';
import '../../services/hive_service.dart';
import '../../widgets/impasto_card.dart';
import 'doa_slide_screen.dart';

/// Tab 2 (Level 2): Menampilkan seluruh doa dalam folder sebagai Card Berseberangan 2 Kolom.
/// Ketika salah satu card diklik, langsung membuka halaman Slide pada indeks doa tersebut.
class DoaGridScreen extends StatelessWidget {
  final String folderId;
  const DoaGridScreen({super.key, required this.folderId});

  void _showAddDoaSheet(BuildContext context, DoaFolderModel folder) {
    final titleCtrl = TextEditingController();
    final latinCtrl = TextEditingController();
    final arabicCtrl = TextEditingController();
    final artiCtrl = TextEditingController();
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
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tambah Doa Baru',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Doa *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Judul doa wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: latinCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Teks Latin *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Teks latin wajib diisi'
                      : null,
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
                    labelText: 'Arti / Terjemahan (Opsional)',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coralPink,
                      foregroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        final newItem = DoaItemModel(
                          id: const Uuid().v4(),
                          title: titleCtrl.text.trim(),
                          latinText: latinCtrl.text.trim(),
                          arabicText: arabicCtrl.text.trim().isEmpty
                              ? null
                              : arabicCtrl.text.trim(),
                          translation: artiCtrl.text.trim().isEmpty
                              ? null
                              : artiCtrl.text.trim(),
                        );
                        folder.items = [...folder.items, newItem];
                        folder.save();
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text(
                      'Simpan Doa',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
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
      valueListenable: HiveService.doaBox.listenable(),
      builder: (context, Box<DoaFolderModel> box, _) {
        final folder = box.get(folderId);
        if (folder == null) {
          return const Scaffold(
            body: Center(child: Text('Folder tidak ditemukan')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(folder.name),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton.filledTonal(
                  onPressed: () => _showAddDoaSheet(context, folder),
                  icon: const Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.coralPink.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: folder.items.isEmpty
              ? const Center(
                  child: Text(
                    'Folder ini masih kosong.\nTekan + untuk menambah doa.',
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(18),
                  // Card berseberangan 2 kolom
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.88,
                  ),
                  itemCount: folder.items.length,
                  itemBuilder: (context, index) {
                    final doa = folder.items[index];
                    return ImpastoCard(
                      onTap: () {
                        // Klik salah satu card langsung membuka slide pada indeks doa tersebut
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DoaSlideScreen(
                              folderTitle: folder.name,
                              hexColor: folder.colorHex,
                              doaList: folder.items,
                              initialIndex: index,
                            ),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.colorFromHex(folder.colorHex)
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            doa.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              doa.latinText,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                color: AppColors.textSecondary,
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
