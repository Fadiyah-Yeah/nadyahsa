import 'package:hive/hive.dart';

/// Model satu bacaan Dzikir beserta progres hitungan Tasbih Digital
class DzikirItemModel {
  String id;
  String title;        // Wajib diisi
  String latinText;    // Wajib diisi
  String? arabicText;  // Opsional
  String? translation; // Opsional
  int targetCount;     // Target hitungan yang diset saat input (misal 33, 100)
  int currentCount;    // Jumlah klik tasbih saat ini

  DzikirItemModel({
    required this.id,
    required this.title,
    required this.latinText,
    this.arabicText,
    this.translation,
    this.targetCount = 33,
    this.currentCount = 0,
  });
}

/// Model Folder Dzikir
class DzikirFolderModel extends HiveObject {
  String id;
  String name;
  String colorHex;
  List<DzikirItemModel> items;

  DzikirFolderModel({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.items,
  });
}

/// Adapter Hive untuk DzikirItemModel (typeId: 3)
class DzikirItemAdapter extends TypeAdapter<DzikirItemModel> {
  @override
  final int typeId = 3;

  @override
  DzikirItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DzikirItemModel(
      id: fields[0] as String,
      title: fields[1] as String,
      latinText: fields[2] as String,
      arabicText: fields[3] as String?,
      translation: fields[4] as String?,
      targetCount: fields[5] as int,
      currentCount: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, DzikirItemModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.latinText)
      ..writeByte(3)
      ..write(obj.arabicText)
      ..writeByte(4)
      ..write(obj.translation)
      ..writeByte(5)
      ..write(obj.targetCount)
      ..writeByte(6)
      ..write(obj.currentCount);
  }
}

/// Adapter Hive untuk DzikirFolderModel (typeId: 4)
class DzikirFolderAdapter extends TypeAdapter<DzikirFolderModel> {
  @override
  final int typeId = 4;

  @override
  DzikirFolderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DzikirFolderModel(
      id: fields[0] as String,
      name: fields[1] as String,
      colorHex: fields[2] as String,
      items: (fields[3] as List).cast<DzikirItemModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, DzikirFolderModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.colorHex)
      ..writeByte(3)
      ..write(obj.items);
  }
}
