import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/ibadah_note_model.dart';
import '../../widgets/impasto_card.dart';

class IbadahNoteDetailScreen extends StatelessWidget {
  final String noteId;

  const IbadahNoteDetailScreen({super.key, required this.noteId});

  void _sortTodos(IbadahNoteModel note) {
    note.todos.sort((a, b) => a.sortMinutes.compareTo(b.sortMinutes));
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('ibadah_notes_box');

    return ValueListenableBuilder(
      valueListenable: box.listenable(keys: [noteId]),
      builder: (context, Box b, _) {
        final raw = b.get(noteId);
        if (raw is! Map) {
          return Scaffold(
            backgroundColor: AppColors.cloudCream,
            appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
            body: const Center(child: Text('Catatan tidak ditemukan')),
          );
        }

        final note = IbadahNoteModel.fromMap(raw);
        _sortTodos(note);
        final cardColor = Color(note.colorValue);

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
              note.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            centerTitle: true,
            actions: [
              // Tombol Reset / Uncheck Semua To-Do
              TextButton.icon(
                onPressed: note.todos.isEmpty
                    ? null
                    : () async {
                        for (final item in note.todos) {
                          item.isDone = false;
                        }
                        await box.put(note.id, note.toMap());
                      },
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
                label: const Text(
                  'Reset',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: cardColor,
            foregroundColor: AppColors.textPrimary,
            elevation: 2,
            onPressed: () => _showTodoFormSheet(context, box, note),
            icon: const Icon(Icons.add_task_rounded),
            label: const Text(
              'Tambah To-Do',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: note.todos.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada daftar to-do di catatan ini.\nKetuk "+ Tambah To-Do" di bawah.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: note.todos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final todo = note.todos[index];
                    return ImpastoCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      backgroundColor: todo.isDone
                          ? cardColor.withValues(alpha: 0.28)
                          : AppColors.cardWhite,
                      child: Row(
                        children: [
                          Checkbox(
                            value: todo.isDone,
                            activeColor: cardColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            onChanged: (val) async {
                              todo.isDone = val ?? false;
                              await box.put(note.id, note.toMap());
                            },
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                todo.isDone = !todo.isDone;
                                await box.put(note.id, note.toMap());
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (todo.timeLabel.isNotEmpty)
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: cardColor.withValues(alpha: 0.35),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        todo.timeLabel,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    todo.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: todo.isDone
                                          ? AppColors.textSecondary
                                          : AppColors.textPrimary,
                                      decoration: todo.isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            iconSize: 19,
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
                                _showTodoFormSheet(
                                  context,
                                  box,
                                  note,
                                  existingTodo: todo,
                                );
                              } else if (val == 'delete') {
                                note.todos.removeWhere((t) => t.id == todo.id);
                                await box.put(note.id, note.toMap());
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('Edit To-Do'),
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
                                    Text('Hapus'),
                                  ],
                                ),
                              ),
                            ],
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

  void _showTodoFormSheet(
    BuildContext context,
    Box box,
    IbadahNoteModel note, {
    IbadahTodoItem? existingTodo,
  }) {
    final isEdit = existingTodo != null;
    final titleCtrl = TextEditingController(text: existingTodo?.title ?? '');
    final timeCtrl = TextEditingController(text: existingTodo?.timeLabel ?? '');
    final quickTimes = [
      'Tahajud',
      'Subuh',
      'Dhuha',
      'Dzuhur',
      'Ashar',
      'Maghrib',
      'Isya',
    ];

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdit ? 'Edit Target To-Do' : 'Tambah Target To-Do',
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
                  labelText: 'Nama Target (misal: Tilawah 2 Lembar) *',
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
                controller: timeCtrl,
                decoration: InputDecoration(
                  labelText: 'Waktu (misal: 05:00 / Ba\'da Subuh)',
                  filled: true,
                  fillColor: AppColors.cardWhite,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.access_time_rounded),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null && ctx.mounted) {
                        timeCtrl.text = picked.format(ctx);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: quickTimes
                    .map(
                      (t) => ActionChip(
                        label: Text(t, style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.cardWhite,
                        onPressed: () => timeCtrl.text = t,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(note.colorValue),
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

                  final item = IbadahTodoItem(
                    id: existingTodo?.id ?? const Uuid().v4(),
                    title: title,
                    timeLabel: timeCtrl.text.trim(),
                    isDone: existingTodo?.isDone ?? false,
                  );

                  if (isEdit) {
                    final idx = note.todos.indexWhere((t) => t.id == existingTodo.id);
                    if (idx != -1) note.todos[idx] = item;
                  } else {
                    note.todos.add(item);
                  }

                  _sortTodos(note);
                  await box.put(note.id, note.toMap());
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(
                  isEdit ? 'Simpan Perubahan' : 'Tambah To-Do',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}