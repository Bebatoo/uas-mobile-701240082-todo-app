import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uas_mobile_todo/app/app.dart';
import 'package:uas_mobile_todo/services/services.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Data bahasa Indonesia untuk format tanggal dan pemilih tanggal.
  await initializeDateFormatting(Helpers.locale);

  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const UasTodoApp(),
    ),
  );
}
