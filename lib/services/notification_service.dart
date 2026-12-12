import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

/// Pengingat tugas berbasis notifikasi lokal.
///
/// Notifikasi dijadwalkan oleh sistem operasi Android, jadi tetap muncul
/// walau aplikasi sudah ditutup dan tanpa koneksi internet. Tidak ada server
/// yang mengirim pesan; istilah "push" di sini berarti notifikasi sistem.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String channelId = 'task_reminders';
  static const String channelName = 'Pengingat tugas';
  static const String channelDescription =
      'Notifikasi saat waktu pengingat tugas tiba.';

  static const AndroidNotificationDetails notificationDetails =
      AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      );

  /// Id notifikasi diturunkan dari id tugas, sehingga memasang pengingat baru
  /// untuk tugas yang sama menggantikan yang lama, bukan menumpuk.
  static int notificationId(int? taskId) => 1000 + (taskId ?? 0);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> initialize() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.max,
      ),
    );

    _initialized = true;
  }

  /// Memasang pengingat setelah [option] berlalu.
  ///
  /// Mengembalikan pesan kegagalan, atau `null` kalau notifikasi terpasang.
  Future<String?> scheduleTaskReminder({
    required Task task,
    required ReminderOption option,
  }) async {
    await initialize();

    final android = _android;
    if (android == null) {
      return 'Pengingat hanya tersedia di Android.';
    }

    final permitted = await android.requestNotificationsPermission() ?? false;
    if (!permitted) {
      return 'Izin notifikasi belum aktif. Buka Pengaturan > Aplikasi > '
          'Tugas Saya > Notifikasi, lalu izinkan.';
    }

    // Tanpa izin alarm presisi, notifikasi tetap dipasang tetapi waktunya
    // bisa bergeser beberapa menit saat perangkat hemat daya.
    if (await android.canScheduleExactNotifications() != true) {
      await android.requestExactAlarmsPermission();
    }
    final usesExactAlarm =
        await android.canScheduleExactNotifications() ?? false;

    try {
      await _plugin.zonedSchedule(
        id: notificationId(task.id),
        title: 'Waktunya mengerjakan tugas',
        body: '${task.title} · ${task.category.label} · '
            '${Helpers.formatTimeIso(task.time)}',
        scheduledDate: tz.TZDateTime.now(tz.local).add(option.duration),
        notificationDetails: const NotificationDetails(
          android: notificationDetails,
        ),
        androidScheduleMode: usesExactAlarm
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'task:${task.id}',
      );
    } catch (error) {
      debugPrint('scheduleTaskReminder: $error');
      return 'Pengingat gagal dipasang. Coba lagi.';
    }

    return null;
  }

  /// Membatalkan pengingat milik satu tugas.
  Future<void> cancelTaskReminder(int? taskId) async {
    await initialize();
    await _plugin.cancel(id: notificationId(taskId));
  }
}
