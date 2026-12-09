import 'package:hive/hive.dart';

/// Model Pengingat Sholat 5 Waktu & Sholat Sunnah/Ibadah Custom
class ReminderModel extends HiveObject {
  String id;
  int notificationId;     // ID integer unik untuk flutter_local_notifications
  String title;
  int hour;
  int minute;
  bool isEnabled;
  bool isMandatoryPrayer; // true = Sholat 5 Waktu default, false = Custom ibadah
  int snoozeMinutes;      // Durasi tunda (snooze) dalam menit
  String accentHex;

  ReminderModel({
    required this.id,
    required this.notificationId,
    required this.title,
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    this.isMandatoryPrayer = false,
    this.snoozeMinutes = 5,
    this.accentHex = 'FFA9C6DE',
  });
}

/// Adapter Hive untuk ReminderModel (typeId: 5)
class ReminderAdapter extends TypeAdapter<ReminderModel> {
  @override
  final int typeId = 5;

  @override
  ReminderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReminderModel(
      id: fields[0] as String,
      notificationId: fields[1] as int,
      title: fields[2] as String,
      hour: fields[3] as int,
      minute: fields[4] as int,
      isEnabled: fields[5] as bool,
      isMandatoryPrayer: fields[6] as bool,
      snoozeMinutes: fields[7] as int,
      accentHex: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ReminderModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.notificationId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.hour)
      ..writeByte(4)
      ..write(obj.minute)
      ..writeByte(5)
      ..write(obj.isEnabled)
      ..writeByte(6)
      ..write(obj.isMandatoryPrayer)
      ..writeByte(7)
      ..write(obj.snoozeMinutes)
      ..writeByte(8)
      ..write(obj.accentHex);
  }
}
