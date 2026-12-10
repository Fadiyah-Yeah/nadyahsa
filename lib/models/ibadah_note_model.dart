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

  /// Mengonversi timeLabel (nama waktu sholat atau format jam HH:mm / AM-PM)
  /// menjadi angka menit sejak 00:00 untuk pengurutan kronologis.
  int get sortMinutes {
    final text = timeLabel.trim().toLowerCase();
    if (text.isEmpty) return 9999; // Tanpa waktu ditaruh paling bawah

    // 1. Cek jika mengandung format angka jam (misal: "05:30", "18.15", "7:30 AM", "6:15 PM")
    final match = RegExp(r'(\d{1,2})[:.](\d{2})').firstMatch(text);
    if (match != null) {
      int hour = int.tryParse(match.group(1)!) ?? 0;
      final minute = int.tryParse(match.group(2)!) ?? 0;

      if (text.contains('pm') && hour < 12) {
        hour += 12;
      } else if (text.contains('am') && hour == 12) {
        hour = 0;
      }
      return hour * 60 + minute;
    }

    // 2. Cek berdasarkan urutan waktu sholat / ibadah harian (pagi ke malam)
    if (text.contains('tahajud') || text.contains('sepertiga malam') || text.contains('sahur')) {
      return 3 * 60; // ~03:00
    }
    if (text.contains('subuh') || text.contains('fajr')) {
      return 4 * 60 + 30; // ~04:30
    }
    if (text.contains('syuruq') || text.contains('pagi')) {
      return 6 * 60; // ~06:00
    }
    if (text.contains('dhuha') || text.contains('duha')) {
      return 8 * 60; // ~08:00
    }
    if (text.contains('dzuhur') || text.contains('zuhur') || text.contains('siang')) {
      return 12 * 60; // ~12:00
    }
    if (text.contains('ashar') || text.contains('asar') || text.contains('sore')) {
      return 15 * 60 + 15; // ~15:15
    }
    if (text.contains('maghrib') || text.contains('magrib') || text.contains('petang')) {
      return 18 * 60; // ~18:00
    }
    if (text.contains('isya') || text.contains('isha') || text.contains('malam')) {
      return 19 * 60 + 30; // ~19:30
    }

    return 9998; // Teks bebas lainnya di atas item tanpa waktu
  }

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
    return 'Simpan $retentionDays hr (sisa$remaining hr)';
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