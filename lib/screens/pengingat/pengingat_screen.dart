import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/reminder_model.dart';
import '../../services/hive_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/impasto_card.dart';

/// Tab 4: Pengingat Sholat 5 Waktu & Sholat Sunnah/Ibadah Custom dengan fitur Snooze.
class PengingatScreen extends StatefulWidget {
  const PengingatScreen({super.key});

  @override
  State<PengingatScreen> createState() => _PengingatScreenState();
}

class _PengingatScreenState extends State<PengingatScreen> {
  late bool _vibrateEnabled;

  @override
  void initState() {
    super.initState();
    _vibrateEnabled = NotificationService.isVibrateEnabled;
  }

  /// Menjadwalkan ulang semua pengingat aktif agar memakai pengaturan getar terbaru
  Future<void> _rescheduleAllActiveReminders() async {
    final allReminders = HiveService.remindersBox.values;
    for (final reminder in allReminders) {
      if (reminder.isEnabled) {
        await NotificationService.scheduleDailyReminder(reminder);
      }
    }
  }

  Future<void> _pickTimeAndUpdate(
      BuildContext context, ReminderModel reminder) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: reminder.hour, minute: reminder.minute),
    );
    if (picked != null) {
      reminder.hour = picked.hour;
      reminder.minute = picked.minute;
      reminder.isEnabled = true;
      await reminder.save();
      await NotificationService.scheduleDailyReminder(reminder);
    }
  }

  void _showAddCustomReminderSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
    int snoozeMinutes = 5;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cloudCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah Pengingat Ibadah',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama Ibadah / Sholat Sunnah',
                  hintText: 'Misal: Sholat Dhuha, Tahajud, Baca Al-Kahfi',
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.borderSoft),
                ),
                tileColor: AppColors.cardWhite,
                leading: const Icon(Icons.access_time_rounded),
                title: const Text('Jam Pengingat'),
                trailing: Text(
                  '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16),
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (picked != null) {
                    setModalState(() => selectedTime = picked);
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Durasi Tombol Snooze:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  DropdownButton<int>(
                    value: snoozeMinutes,
                    borderRadius: BorderRadius.circular(16),
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5 Menit')),
                      DropdownMenuItem(value: 10, child: Text('10 Menit')),
                      DropdownMenuItem(value: 15, child: Text('15 Menit')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => snoozeMinutes = val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sageGreen,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () async {
                    final name = titleCtrl.text.trim();
                    if (name.isNotEmpty) {
                      final newReminder = ReminderModel(
                        id: const Uuid().v4(),
                        notificationId:
                            DateTime.now().millisecondsSinceEpoch.remainder(100000),
                        title: name,
                        hour: selectedTime.hour,
                        minute: selectedTime.minute,
                        isEnabled: true,
                        isMandatoryPrayer: false,
                        snoozeMinutes: snoozeMinutes,
                        accentHex: 'FFF2A7A0',
                      );
                      await HiveService.remindersBox
                          .put(newReminder.id, newReminder);
                      await NotificationService.scheduleDailyReminder(
                          newReminder);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Simpan Pengingat',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVibrationSettingsCard() {
    return ImpastoCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.vibration_rounded,
                size: 20,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Getar saat pengingat berbunyi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Menggunakan nada notifikasi default perangkat',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _vibrateEnabled,
                activeThumbColor: AppColors.sageGreen,
                onChanged: (val) async {
                  await NotificationService.setVibrateEnabled(val);
                  await _rescheduleAllActiveReminders();
                  if (mounted) {
                    setState(() => _vibrateEnabled = val);
                  }
                },
              ),
            ],
          ),
          // Align(
          //   alignment: Alignment.centerRight,
          //   child: TextButton.icon(
          //     onPressed: () {
          //       NotificationService.scheduleTestAlarm5Seconds();
          //       ScaffoldMessenger.of(context).showSnackBar(
          //         const SnackBar(
          //           content: Text(
          //             'Tes pengingat diset! Tutup aplikasi atau kunci layar, akan bunyi dalam 5 detik.',
          //           ),
          //         ),
          //       );
          //     },
          //     icon: const Icon(Icons.notifications_active_rounded, size: 17),
          //     label: const Text(
          //       'Tes Bunyi (5 dtk)',
          //       style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat Sholat & Ibadah'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              onPressed: () => _showAddCustomReminderSheet(context),
              icon: const Icon(Icons.alarm_add_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.sageGreen.withValues(alpha: 0.45),
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.remindersBox.listenable(),
        builder: (context, Box<ReminderModel> box, _) {
          final all = box.values.toList();
          final mandatory = all.where((e) => e.isMandatoryPrayer).toList();
          final custom = all.where((e) => !e.isMandatoryPrayer).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _buildVibrationSettingsCard(),
              const SizedBox(height: 18),
              const Text(
                'Sholat 5 Waktu (Ketuk jam untuk mengatur)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              ...mandatory.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildReminderTile(context, r),
                  )),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sholat Sunnah & Ibadah Custom',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddCustomReminderSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              if (custom.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Belum ada pengingat sholat sunnah/ibadah tambahan.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                ...custom.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildReminderTile(context, r),
                    )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReminderTile(BuildContext context, ReminderModel reminder) {
    final timeFormatted =
        '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}';
    final accent = AppColors.colorFromHex(reminder.accentHex);

    return ImpastoCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: () => _pickTimeAndUpdate(context, reminder),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 46,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      timeFormatted,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.cloudCream,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Snooze ${reminder.snoozeMinutes}m',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!reminder.isMandatoryPrayer)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 20, color: AppColors.textSecondary),
              onPressed: () async {
                await NotificationService.cancelReminder(reminder.notificationId);
                await reminder.delete();
              },
            ),
          Switch(
            value: reminder.isEnabled,
            activeThumbColor: AppColors.sageGreen,
            onChanged: (val) async {
              reminder.isEnabled = val;
              await reminder.save();
              await NotificationService.scheduleDailyReminder(reminder);
            },
          ),
        ],
      ),
    );
  }
}