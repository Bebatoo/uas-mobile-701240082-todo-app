import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_todo/config/theme/app_theme.dart';
import 'package:uas_mobile_todo/utils/reminder_option.dart';
import 'package:uas_mobile_todo/widgets/reminder_sheet.dart';

void main() {
  testWidgets('memilih jeda menutup sheet dengan pilihan itu', (tester) async {
    ReminderOption? picked;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  picked = await ReminderSheet.show(context);
                },
                child: const Text('Buka pengingat'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka pengingat'));
    await tester.pumpAndSettle();

    expect(find.text('Ingatkan saya'), findsOneWidget);
    expect(find.text('5 menit'), findsOneWidget);

    await tester.tap(find.text('15 menit'));
    await tester.pumpAndSettle();

    expect(picked, ReminderOption.in15Minutes);
    expect(find.text('Ingatkan saya'), findsNothing);
  });
}
