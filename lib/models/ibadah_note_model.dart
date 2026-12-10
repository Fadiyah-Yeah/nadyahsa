class IbadahTodoItem {
  String id;
  String title;
  String timeLabel;
  bool isDone;

  IbadahTodoItem({
    required this.id,
    required this.title,
    this.timeLabel = '',
    this.isDone = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'timeLabel': timeLabel,
    'isDone': isDone,
  };

  factory IbadahTodoItem.fromMap(Map<dynamic, dynamic> map) => IbadahTodoItem(
    id: map['id']?.toString() ?? '',
    title: map['title']?.toString() ?? '',
    timeLabel: map['timeLabel']?.toString() ?? '',
    isDone: map['isDone'] == true,
  );
}

class IbadahNoteModel {
  String id;
  String title;
  int colorValue; // Menyimpan nilai integer Color (misal AppColors.sageGreen.toARGB32())
  int? retentionDays; // null atau 0 = Selamanya; > 0 = Terhapus otomatis setelah X hari
  DateTime createdAt;
  List<IbadahTodoItem> todos;

  IbadahNoteModel({
    required this.id,
    required this.title,
    required this.colorValue,
    this.retentionDays,
    required this.createdAt,
    required this.todos,
  });

  bool get isExpired {
    if (retentionDays == null || retentionDays! <= 0) return false;
    final expiryDate = createdAt.add(Duration(days: retentionDays!));
    return DateTime.now().isAfter(expiryDate);
  }

  String get retentionLabel {
    if (retentionDays == null || retentionDays! <= 0) {
      return 'Disimpan Selamanya';
    }
    final remaining = createdAt
        .add(Duration(days: retentionDays!))
        .difference(DateTime.now())
        .inDays;
    if (remaining <= 0) return 'Berakhir hari ini';
    return 'Simpan $retentionDays hr (sisa $remaining hr)';
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'colorValue': colorValue,
    'retentionDays': retentionDays,
    'createdAt': createdAt.toIso8601String(),
    'todos': todos.map((e) => e.toMap()).toList(),
  };

  factory IbadahNoteModel.fromMap(Map<dynamic, dynamic> map) {
    final rawTodos = (map['todos'] as List?) ?? [];
    return IbadahNoteModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Catatan Ibadah',
      colorValue: (map['colorValue'] as int?) ?? 0xFFB8D8BA,
      retentionDays: map['retentionDays'] as int?,
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      todos: rawTodos
          .map((e) => IbadahTodoItem.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
    );
  }
}
