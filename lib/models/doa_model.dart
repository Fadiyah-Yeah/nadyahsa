import 'package:hive/hive.dart';

/// Model satu bacaan Doa di dalam folder
class DoaItemModel {
  String id;
  String title;        // Wajib diisi
  String latinText;    // Wajib diisi
  String? arabicText;  // Opsional
  String? translation; // Opsional

  DoaItemModel({
    required this.id,
    required this.title,
    required this.latinText,
    this.arabicText,
    this.translation,
  });
}

/// Model Folder Doa yang menampung daftar DoaItemModel
class DoaFolderModel extends HiveObject {
  String id;
  String name;
  String colorHex;
  List<DoaItemModel> items;

  DoaFolderModel({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.items,
  });
}

/// Adapter Hive untuk DoaItemModel (typeId: 1)
class DoaItemAdapter extends TypeAdapter<DoaItemModel> {
  @override
  final int typeId = 1;

  @override
  DoaItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DoaItemModel(
      id: fields[0] as String,
      title: fields[1] as String,
      latinText: fields[2] as String,
      arabicText: fields[3] as String?,
      translation: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DoaItemModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.latinText)
      ..writeByte(3)
      ..write(obj.arabicText)
      ..writeByte(4)
      ..write(obj.translation);
  }
}

/// Adapter Hive untuk DoaFolderModel (typeId: 2)
class DoaFolderAdapter extends TypeAdapter<DoaFolderModel> {
  @override
  final int typeId = 2;

  @override
  DoaFolderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DoaFolderModel(
      id: fields[0] as String,
      name: fields[1] as String,
      colorHex: fields[2] as String,
      items: (fields[3] as List).cast<DoaItemModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, DoaFolderModel obj) {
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
