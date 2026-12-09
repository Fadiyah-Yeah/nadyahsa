import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/reminder_model.dart';

/// Handler aksi background ketika tombol Snooze pada notifikasi ditekan pengguna
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  if (response.actionId == 'SNOOZE_ACTION') {
    final payloadParts = (response.payload ?? '').split('|');
    if (payloadParts.length >= 3) {
      final id = int.tryParse(payloadParts[0]) ?? 999;
      final title = payloadParts[1];
      final snoozeMinutes = int.tryParse(payloadParts[2]) ?? 5;
      NotificationService.scheduleSnooze(
        notificationId: id + 5000,
        title: title,
        snoozeMinutes: snoozeMinutes,
      );
    }
  }
}

/// Service penjadwalan alarm harian sholat & ibadah custom lengkap dengan tombol Snooze.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

 static Future<void> init() async {
    tz.initializeTimeZones();
    final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: notificationTapBackground,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Minta izin notifikasi & exact alarm pada Android 13+
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
  }

  /// Menjadwalkan pengingat harian pada jam & menit yang ditentukan user
  static Future<void> scheduleDailyReminder(ReminderModel reminder) async {
    await cancelReminder(reminder.notificationId);
    if (!reminder.isEnabled) return;

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      reminder.hour,
      reminder.minute,
    );

    // Jika jam hari ini sudah lewat, jadwalkan otomatis untuk keesokan harinya
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final androidDetails = AndroidNotificationDetails(
      'nadyahsa_alarm_channel',
      'Pengingat Sholat & Ibadah',
      channelDescription: 'Alarm pengingat waktu sholat dan ibadah harian Nadyahsa',
      importance: Importance.max,
      priority: Priority.high,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'SNOOZE_ACTION',
          'Snooze (${reminder.snoozeMinutes} mnt)',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    );

    await _plugin.zonedSchedule(
      reminder.notificationId,
      'Waktunya ${reminder.title}',
      'Mari luangkan waktu sejenak untuk bermunajat kepada Allah.',
      scheduledDate,
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Berulang setiap hari
      payload:
          '${reminder.notificationId}|${reminder.title}|${reminder.snoozeMinutes}',
    );
  }

  /// Menjadwalkan ulang alarm setelah tombol Snooze ditekan
  static Future<void> scheduleSnooze({
    required int notificationId,
    required String title,
    required int snoozeMinutes,
  }) async {
    final snoozeTime =
        tz.TZDateTime.now(tz.local).add(Duration(minutes: snoozeMinutes));

    const androidDetails = AndroidNotificationDetails(
      'nadyahsa_alarm_channel',
      'Pengingat Sholat & Ibadah',
      channelDescription: 'Pengingat ulang setelah snooze',
      importance: Importance.max,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      notificationId,
      'Pengingat Ulang: $title',
      'Waktu tunda ($snoozeMinutes menit) telah selesai.',
      snoozeTime,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelReminder(int notificationId) async {
    await _plugin.cancel(notificationId);
  }
}
