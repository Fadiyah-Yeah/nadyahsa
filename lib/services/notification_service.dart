import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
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

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _settingsBoxName = 'alarm_settings_box';

  // Getter pengaturan tersimpan
  static Box get _settingsBox => Hive.box(_settingsBoxName);

  static bool get isVibrateEnabled =>
      _settingsBox.get('vibrate_enabled', defaultValue: true) as bool;

  static String? get customAudioPath =>
      _settingsBox.get('custom_audio_path') as String?;

  static String get customAudioName =>
      _settingsBox.get('custom_audio_name', defaultValue: 'Nada Alarm Bawaan')
          as String;

  static int get _channelVersion =>
      _settingsBox.get('channel_version', defaultValue: 1) as int;

  static String get _currentChannelId => 'nadyahsa_alarm_ch_$_channelVersion';

  static Future<void> init() async {
    if (!Hive.isBoxOpen(_settingsBoxName)) {
      await Hive.openBox(_settingsBoxName);
    }

    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }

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

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();

    await _recreateNotificationChannel();
  }

  /// Membuat ulang channel notifikasi setiap kali suara atau getar diubah
  static Future<void> _recreateNotificationChannel() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return;

    final audioPath = customAudioPath;
    final hasValidCustomFile =
        audioPath != null && audioPath.isNotEmpty && File(audioPath).existsSync();

    final AndroidNotificationSound? sound = hasValidCustomFile
        ? UriAndroidNotificationSound(Uri.file(audioPath).toString())
        : null;

    await androidImpl.createNotificationChannel(
      AndroidNotificationChannel(
        _currentChannelId,
        'Alarm Ibadah Nadyahsa ($_channelVersion)',
        description: 'Alarm pengingat waktu sholat dan ibadah harian',
        importance: Importance.max,
        playSound: true,
        sound: sound,
        enableVibration: isVibrateEnabled,
        vibrationPattern: isVibrateEnabled
            ? Int64List.fromList([0, 800, 400, 800, 400, 800])
            : null,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
    );
  }

  /// Simpan pengaturan getar ON/OFF & perbarui channel
  static Future<void> setVibrateEnabled(bool enabled) async {
    await _settingsBox.put('vibrate_enabled', enabled);
    await _settingsBox.put('channel_version', _channelVersion + 1);
    await _recreateNotificationChannel();
  }

  /// Simpan file musik pilihan pengguna & perbarui channel
  static Future<void> setCustomAudio({
    required String? filePath,
    required String fileName,
  }) async {
    await _settingsBox.put('custom_audio_path', filePath);
    await _settingsBox.put('custom_audio_name', fileName);
    await _settingsBox.put('channel_version', _channelVersion + 1);
    await _recreateNotificationChannel();
  }

  static AndroidNotificationDetails _buildAlarmDetails({
    required String actionLabel,
  }) {
    final audioPath = customAudioPath;
    final hasValidCustomFile =
        audioPath != null && audioPath.isNotEmpty && File(audioPath).existsSync();

    final AndroidNotificationSound? sound = hasValidCustomFile
        ? UriAndroidNotificationSound(Uri.file(audioPath).toString())
        : null;

    return AndroidNotificationDetails(
      _currentChannelId,
      'Alarm Ibadah Nadyahsa ($_channelVersion)',
      channelDescription: 'Alarm pengingat waktu sholat dan ibadah harian',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: sound,
      enableVibration: isVibrateEnabled,
      vibrationPattern: isVibrateEnabled
          ? Int64List.fromList([0, 800, 400, 800, 400, 800])
          : null,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      // FLAG_INSISTENT (4): Suara & getar alarm berulang terus sampai di-dismiss / snooze
      additionalFlags: Int32List.fromList(<int>[4]),
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'SNOOZE_ACTION',
          actionLabel,
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    );
  }

  /// Menjadwalkan pengingat harian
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

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final androidDetails = _buildAlarmDetails(
      actionLabel: 'Snooze (${reminder.snoozeMinutes} mnt)',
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
      matchDateTimeComponents: DateTimeComponents.time,
      payload:
          '${reminder.notificationId}|${reminder.title}|${reminder.snoozeMinutes}',
    );
  }

  /// Tes cepat 5 detik untuk menguji suara & getar pilihan pengguna
  static Future<void> scheduleTestAlarm5Seconds() async {
    final testTime = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
    final androidDetails = _buildAlarmDetails(
      actionLabel: 'Snooze (5 mnt)',
    );

    await _plugin.zonedSchedule(
      8888,
      'Tes Alarm Nadyahsa',
      'Suara: $customAudioName',
      testTime,
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: '8888|Tes Alarm Nadyahsa|5',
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

    final androidDetails = _buildAlarmDetails(
      actionLabel: 'Snooze ($snoozeMinutes mnt)',
    );

    await _plugin.zonedSchedule(
      notificationId,
      'Pengingat Ulang: $title',
      'Waktu tunda ($snoozeMinutes menit) telah selesai.',
      snoozeTime,
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: '$notificationId|$title|$snoozeMinutes',
    );
  }

  static Future<void> cancelReminder(int notificationId) async {
    await _plugin.cancel(notificationId);
  }
}