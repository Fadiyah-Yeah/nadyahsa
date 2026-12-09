import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/daily_target_model.dart';
import '../models/doa_model.dart';
import '../models/dzikir_model.dart';
import '../models/reminder_model.dart';

/// Mengelola inisialisasi Hive, registrasi adapter, dan pengisian data awal (seeding).
class HiveService {
  static const String targetsBoxName = 'daily_targets_box';
  static const String doaBoxName = 'doa_folders_box';
  static const String dzikirBoxName = 'dzikir_folders_box';
  static const String remindersBoxName = 'reminders_box';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Registrasi seluruh TypeAdapter manual
    Hive.registerAdapter(DailyTargetAdapter());
    Hive.registerAdapter(DoaItemAdapter());
    Hive.registerAdapter(DoaFolderAdapter());
    Hive.registerAdapter(DzikirItemAdapter());
    Hive.registerAdapter(DzikirFolderAdapter());
    Hive.registerAdapter(ReminderAdapter());

    // Buka semua Box lokal
    await Hive.openBox<DailyTargetModel>(targetsBoxName);
    await Hive.openBox<DoaFolderModel>(doaBoxName);
    await Hive.openBox<DzikirFolderModel>(dzikirBoxName);
    await Hive.openBox<ReminderModel>(remindersBoxName);

    await _seedDefaultDataIfEmpty();
  }

  static Box<DailyTargetModel> get targetsBox =>
      Hive.box<DailyTargetModel>(targetsBoxName);
  static Box<DoaFolderModel> get doaBox =>
      Hive.box<DoaFolderModel>(doaBoxName);
  static Box<DzikirFolderModel> get dzikirBox =>
      Hive.box<DzikirFolderModel>(dzikirBoxName);
  static Box<ReminderModel> get remindersBox =>
      Hive.box<ReminderModel>(remindersBoxName);

  /// Mengisi contoh data awal saat Nadyahsa baru pertama kali dibuka
  static Future<void> _seedDefaultDataIfEmpty() async {
    const uuid = Uuid();

    // 1. Seed Sholat 5 Waktu default jika box pengingat masih kosong
    if (remindersBox.isEmpty) {
      final mandatoryPrayers = [
        ReminderModel(
          id: uuid.v4(),
          notificationId: 101,
          title: 'Sholat Subuh',
          hour: 4,
          minute: 35,
          isEnabled: true,
          isMandatoryPrayer: true,
          snoozeMinutes: 5,
          accentHex: 'FFBDD1A0',
        ),
        ReminderModel(
          id: uuid.v4(),
          notificationId: 102,
          title: 'Sholat Dzuhur',
          hour: 12,
          minute: 0,
          isEnabled: true,
          isMandatoryPrayer: true,
          snoozeMinutes: 5,
          accentHex: 'FFF5D68E',
        ),
        ReminderModel(
          id: uuid.v4(),
          notificationId: 103,
          title: 'Sholat Ashar',
          hour: 15,
          minute: 15,
          isEnabled: true,
          isMandatoryPrayer: true,
          snoozeMinutes: 5,
          accentHex: 'FFC8BFE7',
        ),
        ReminderModel(
          id: uuid.v4(),
          notificationId: 104,
          title: 'Sholat Maghrib',
          hour: 18,
          minute: 5,
          isEnabled: true,
          isMandatoryPrayer: true,
          snoozeMinutes: 5,
          accentHex: 'FFF2A7A0',
        ),
        ReminderModel(
          id: uuid.v4(),
          notificationId: 105,
          title: 'Sholat Isya',
          hour: 19,
          minute: 20,
          isEnabled: true,
          isMandatoryPrayer: true,
          snoozeMinutes: 5,
          accentHex: 'FFA9C6DE',
        ),
      ];
      for (final p in mandatoryPrayers) {
        await remindersBox.put(p.id, p);
      }
    }

    // 2. Seed Folder Doa & contoh doa agar pengguna langsung merasakan fitur slide
    if (doaBox.isEmpty) {
      final folder = DoaFolderModel(
        id: uuid.v4(),
        name: 'Doa Harian',
        colorHex: 'FFA9C6DE',
        items: [
          DoaItemModel(
            id: uuid.v4(),
            title: 'Doa Sebelum Tidur',
            arabicText: 'بِاسْمِكَ اللّٰهُمَّ أَحْيَا وَأَمُوْتُ',
            latinText: 'Bismika Allahumma ahyaa wa amuut',
            translation: 'Dengan nama-Mu ya Allah aku hidup dan aku mati.',
          ),
          DoaItemModel(
            id: uuid.v4(),
            title: 'Doa Bangun Tidur',
            arabicText: 'اَلْحَمْدُ لِلّٰهِ الَّذِيْ أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُوْرُ',
            latinText: 'Alhamdulillahil ladzii ahyaanaa ba’da maa amaatanaa wa ilaihin nusyuur',
            translation: 'Segala puji bagi Allah yang telah menghidupkan kami setelah mematikan kami, dan kepada-Nya kami kembali.',
          ),
        ],
      );
      await doaBox.put(folder.id, folder);
    }

    // 3. Seed Folder Dzikir & Tasbih contoh
    if (dzikirBox.isEmpty) {
      final folder = DzikirFolderModel(
        id: uuid.v4(),
        name: 'Dzikir Setelah Sholat',
        colorHex: 'FFC8BFE7',
        items: [
          DzikirItemModel(
            id: uuid.v4(),
            title: 'Subhanallah',
            arabicText: 'سُبْحَانَ اللّٰهِ',
            latinText: 'Subhanallah',
            translation: 'Maha Suci Allah',
            targetCount: 33,
            currentCount: 0,
          ),
          DzikirItemModel(
            id: uuid.v4(),
            title: 'Alhamdulillah',
            arabicText: 'اَلْحَمْدُ لِلّٰهِ',
            latinText: 'Alhamdulillah',
            translation: 'Segala puji bagi Allah',
            targetCount: 33,
            currentCount: 0,
          ),
          DzikirItemModel(
            id: uuid.v4(),
            title: 'Allahu Akbar',
            arabicText: 'اللّٰهُ أَكْبَرُ',
            latinText: 'Allahu Akbar',
            translation: 'Allah Maha Besar',
            targetCount: 33,
            currentCount: 0,
          ),
        ],
      );
      await dzikirBox.put(folder.id, folder);
    }
  }
}
