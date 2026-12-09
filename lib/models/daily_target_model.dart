import 'package:hive/hive.dart';

/// Model Target Ibadah Harian (Notes Checklist di halaman Home)
class DailyTargetModel extends HiveObject {
  String id;
  String title;
  bool isCompleted;
  DateTime createdAt;

  DailyTargetModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });
}

/// TypeAdapter manual untuk Hive (typeId: 0) sehingga tidak perlu build_runner
class DailyTargetAdapter extends TypeAdapter<DailyTargetModel> {
  @override
  final int typeId = 0;

  @override
  DailyTargetModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyTargetModel(
      id: fields[0] as String,
      title: fields[1] as String,
      isCompleted: fields[2] as bool,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailyTargetModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.isCompleted)
      ..writeByte(3)
      ..write(obj.createdAt);
  }
}
