import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_todo/services/notification_service.dart';
import 'package:uas_mobile_todo/utils/reminder_option.dart';

void main() {
  group('ReminderOption', () {
    test('menyediakan pilihan menit, jam, dan hari', () {
      expect(ReminderOption.values, hasLength(6));
      expect(ReminderOption.in5Minutes.duration, const Duration(minutes: 5));
      expect(ReminderOption.in30Minutes.duration, const Duration(minutes: 30));
      expect(ReminderOption.in3Hours.duration, const Duration(hours: 3));
      expect(ReminderOption.in1Day.duration, const Duration(days: 1));
    });

    test('label menyebut satuannya', () {
      expect(ReminderOption.in15Minutes.label, '15 menit');
      expect(ReminderOption.in1Hour.label, '1 jam');
      expect(ReminderOption.in1Day.label, '1 hari');
    });
  });

  group('NotificationService.notificationId', () {
    test('tiap tugas mendapat id notifikasi sendiri', () {
      expect(
        NotificationService.notificationId(1),
        isNot(NotificationService.notificationId(2)),
      );
    });

    test('id stabil untuk tugas yang sama', () {
      expect(
        NotificationService.notificationId(7),
        NotificationService.notificationId(7),
      );
    });

    test('tugas tanpa id tetap punya id notifikasi', () {
      expect(NotificationService.notificationId(null), 1000);
    });
  });
}
