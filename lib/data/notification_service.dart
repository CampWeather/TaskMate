import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';

/// Layanan notifikasi lokal untuk pengingat deadline tugas.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _channelId = 'taskmate_deadline_channel';
  static const _channelName = 'Pengingat Deadline';
  static const _channelDesc = 'Notifikasi pengingat jadwal dan deadline tugas';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Inisialisasi plugin notifikasi dan zona waktu lokal (WIB).
  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: settings);

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService.init gagal: $e');
    }
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      );

  /// Menjadwalkan ulang notifikasi untuk semua tugas yang belum selesai.
  Future<void> syncDeadlines(List<Task> tasks) async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      final now = DateTime.now();

      for (final task in tasks) {
        if (task.isDone || task.id == null) continue;

        // Jadwalkan H-1 pukul 09:00, atau 1 jam sebelum deadline jika sudah dekat.
        var remindAt = DateTime(
          task.deadline.year,
          task.deadline.month,
          task.deadline.day - 1,
          9,
          0,
        );
        if (!remindAt.isAfter(now)) {
          remindAt = task.deadline.subtract(const Duration(hours: 1));
        }
        if (!remindAt.isAfter(now)) continue;

        final scheduled = tz.TZDateTime.from(remindAt, tz.local);
        final picInfo =
            task.memberName != null ? ' • PIC: ${task.memberName}' : '';

        await _plugin.zonedSchedule(
          id: task.id!,
          title: 'Deadline Mendekat: ${task.title}',
          body: 'Proyek ${task.projectName ?? '-'}$picInfo',
          scheduledDate: scheduled,
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('NotificationService.syncDeadlines gagal: $e');
    }
  }

  /// Menampilkan notifikasi ringkasan deadline secara langsung.
  Future<void> showDeadlineSummary(List<Task> tasks) async {
    if (!_initialized) return;
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final overdue = tasks.where((t) => t.isOverdue).length;
    final dueToday = tasks
        .where((t) =>
            !t.isDone && !t.isOverdue && !t.deadline.isAfter(endOfToday))
        .length;
    final active = tasks.where((t) => !t.isDone).length;

    final String body;
    if (overdue > 0 || dueToday > 0) {
      body = '$overdue tugas terlambat, $dueToday jatuh tempo hari ini '
          '($active tugas aktif).';
    } else if (active > 0) {
      body = '$active tugas aktif terjaga aman sebelum deadline.';
    } else {
      body = 'Semua tugas sudah selesai. Kerja bagus!';
    }

    await _plugin.show(
      id: 999001,
      title: 'Pengingat Deadline TaskMate PM',
      body: body,
      notificationDetails: _details,
    );
  }
}
