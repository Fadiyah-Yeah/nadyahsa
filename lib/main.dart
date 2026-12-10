import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'screens/main_nav/main_nav_screen.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';

/// Entry point aplikasi Nadyahsa.
/// Menginisialisasi format tanggal Indonesia, database lokal Hive, dan alarm notifikasi.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await HiveService.init();
  await NotificationService.init();
  await Hive.openBox('ibadah_notes_box');

  // Jadwalkan ulang semua pengingat yang aktif saat aplikasi dibuka
  for (final reminder in HiveService.remindersBox.values) {
    if (reminder.isEnabled) {
      await NotificationService.scheduleDailyReminder(reminder);
    }
  }

  runApp(const NadyahsaApp());
}

class NadyahsaApp extends StatelessWidget {
  const NadyahsaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nadyahsa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavScreen(),
    );
  }
}
