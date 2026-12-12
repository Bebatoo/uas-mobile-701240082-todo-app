import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uas_mobile_todo/services/services.dart';

/// Di-override di `main()` dengan instance yang sudah diinisialisasi.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
