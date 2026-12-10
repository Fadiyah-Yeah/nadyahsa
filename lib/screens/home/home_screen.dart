import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/ibadah_note_model.dart';
import '../../widgets/impasto_card.dart';
import 'ibadah_note_detail_screen.dart';

/// Tab 1: Halaman Home berisi Hero Widget Jam Berjalan (Oil Painting Sky)
/// dan Daftar Catatan Target Ibadah Per Waktu.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  final Box _notesBox = Hive.box('ibadah_notes_box');

  @override
  void initState() {
    super.initState();
    _cleanExpiredNotes();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  /// Otomatis menghapus file catatan yang masa simpannya sudah habis
  Future<void> _cleanExpiredNotes() async {
    final expiredKeys = <dynamic>[];
    for (final key in _notesBox.keys) {
      final raw = _notesBox.get(key);
      if (raw is Map) {
        final note = IbadahNoteModel.fromMap(raw);
        if (note.isExpired) expiredKeys.add(key);
      }
    }
    if (expiredKeys.isNotEmpty) {
      await _notesBox.deleteAll(expiredKeys);
    }
  }

  /// Bottom sheet untuk membuat atau mengedit File Catatan Target
  void _showNoteFormSheet({IbadahNoteModel? existingNote}) {
    final isEdit = existingNote != null;
    final titleCtrl = TextEditingController(text: existingNote?.title ?? '');
    final customDaysCtrl = TextEditingController(
      text: (existingNote?.retentionDays != null &&
              existingNote!.retentionDays! > 0)
          ? existingNote.retentionDays.toString()
          : '',
    );

    int? selectedPreset = existingNote?.retentionDays;
    if (selectedPreset != null &&
        selectedPreset != 1 &&
        selectedPreset != 7 &&
        selectedPreset != 30) {
      selectedPreset = -1;
    }

    final colors = [
      AppColors.sageGreen,
      AppColors.coralPink,
      AppColors.buttercreamYellow,
      AppColors.lilacLavender,
      AppColors.skyBlue,
    ];
    int selectedColorValue =
        existingNote?.colorValue ?? colors.first.toARGB32();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cloudCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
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
                  isEdit ? 'Edit Catatan Ibadah' : 'Buat Catatan Target',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Judul Catatan (misal: Rutinitas Harian) *',
                    filled: true,
                    fillColor: AppColors.cardWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Berapa lama catatan ini disimpan?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _durationChip('Selamanya', selectedPreset == null, () {
                      setSheetState(() => selectedPreset = null);
                    }),
                    _durationChip('1 Hari', selectedPreset == 1, () {
                      setSheetState(() => selectedPreset = 1);
                    }),
                    _durationChip('7 Hari', selectedPreset == 7, () {
                      setSheetState(() => selectedPreset = 7);
                    }),
                    _durationChip('30 Hari', selectedPreset == 30, () {
                      setSheetState(() => selectedPreset = 30);
                    }),
                    _durationChip('Custom Hari', selectedPreset == -1, () {
                      setSheetState(() => selectedPreset = -1);
                    }),
                  ],
                ),
                if (selectedPreset == -1) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: customDaysCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Jumlah hari penyimpanan (misal: 14)',
                      filled: true,
                      fillColor: AppColors.cardWhite,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Warna Label Catatan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: colors.map((c) {
                    final val = c.toARGB32();
                    final isSelected = selectedColorValue == val;
                    return GestureDetector(
                      onTap: () =>
                          setSheetState(() => selectedColorValue = val),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: AppColors.textPrimary,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(selectedColorValue),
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

                    int? finalRetention;
                    if (selectedPreset == -1) {
                      finalRetention =
                          int.tryParse(customDaysCtrl.text.trim());
                    } else {
                      finalRetention = selectedPreset;
                    }

                    final id = existingNote?.id ?? const Uuid().v4();
                    final note = IbadahNoteModel(
                      id: id,
                      title: title,
                      colorValue: selectedColorValue,
                      retentionDays: finalRetention,
                      createdAt: existingNote?.createdAt ?? DateTime.now(),
                      todos: existingNote?.todos ?? [],
                    );

                    await _notesBox.put(id, note.toMap());
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Buat Catatan',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _durationChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.sageGreen,
      backgroundColor: AppColors.cardWhite,
      labelStyle: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
    );
  }

  void _confirmDeleteNote(IbadahNoteModel note) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cloudCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Hapus Catatan?'),
        content: Text(
          'Catatan "${note.title}" beserta seluruh daftar to-do di dalamnya akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await _notesBox.delete(note.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: AppColors.coralPink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm:ss').format(_now);
    final dateStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_now);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Widget Jam Berjalan
            Container(
              width: double.infinity,
              height: 195,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.skyBlue.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
                image: const DecorationImage(
                  image: AssetImage('assets/images/hero_oil_sky.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.80),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Nadyahsa • Assalamu’alaikum ✨',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0x553D3B40),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0x553D3B40),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Header Catatan Target Ibadah
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Catatan Target Ibadah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _showNoteFormSheet(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttercreamYellow,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.note_add_rounded, size: 18),
                  label: const Text(
                    'Catatan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Daftar File Catatan Target
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _notesBox.listenable(),
                builder: (context, Box box, _) {
                  final notes = box.values
                      .whereType()
                      .map((e) => IbadahNoteModel.fromMap(e))
                      .where((n) => !n.isExpired)
                      .toList()
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                  if (notes.isEmpty) {
                    return Center(
                      child: Text(
                        'Belum ada catatan target ibadah.\nKetuk "+ Catatan" untuk membuat daftar to-do per waktu!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: notes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      final cardColor = Color(note.colorValue);
                      final doneCount =
                          note.todos.where((t) => t.isDone).length;
                      final totalCount = note.todos.length;

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  IbadahNoteDetailScreen(noteId: note.id),
                            ),
                          );
                        },
                        child: ImpastoCard(
                          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                          backgroundColor: cardColor.withValues(alpha: 0.24),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: cardColor.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.checklist_rounded,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      note.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$doneCount/$totalCount selesai • ${note.retentionLabel}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                iconSize: 20,
                                color: AppColors.cardWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                icon: const Icon(
                                  Icons.more_vert_rounded,
                                  color: AppColors.textPrimary,
                                ),
                                onSelected: (val) async {
                                  if (val == 'edit') {
                                    _showNoteFormSheet(existingNote: note);
                                  } else if (val == 'reset') {
                                    for (final t in note.todos) {
                                      t.isDone = false;
                                    }
                                    await _notesBox.put(note.id, note.toMap());
                                  } else if (val == 'delete') {
                                    _confirmDeleteNote(note);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit_rounded, size: 18),
                                        SizedBox(width: 8),
                                        Text('Edit Catatan'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'reset',
                                    child: Row(
                                      children: [
                                        Icon(Icons.refresh_rounded, size: 18),
                                        SizedBox(width: 8),
                                        Text('Reset / Uncheck Semua'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: AppColors.coralPink,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Hapus Catatan'),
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}