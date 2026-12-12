import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uas_mobile_todo/config/theme/app_theme.dart';
import 'package:uas_mobile_todo/data/models/task.dart';
import 'package:uas_mobile_todo/utils/helpers.dart';
import 'package:uas_mobile_todo/utils/task_category.dart';
import 'package:uas_mobile_todo/widgets/empty_state.dart';
import 'package:uas_mobile_todo/widgets/task_tile.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(Helpers.locale);
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    );
  }

  group('EmptyState', () {
    testWidgets('menampilkan sebab dan aksi lanjutan', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        wrap(
          EmptyState(
            icon: Icons.event_available_outlined,
            title: 'Belum ada tugas',
            message: 'Tambahkan tugas supaya hari Anda punya rencana.',
            actionLabel: 'Tambah tugas',
            onAction: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Belum ada tugas'), findsOneWidget);
      expect(
        find.text('Tambahkan tugas supaya hari Anda punya rencana.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Tambah tugas'));
      expect(tapped, isTrue);
    });

    testWidgets('tidak menampilkan tombol kalau tidak ada aksi', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const EmptyState(
            icon: Icons.check_circle_outline,
            title: 'Semua tugas sudah selesai',
            message: 'Tidak ada tugas yang menunggu.',
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });
  });

  group('TaskTile', () {
    const task = Task(
      id: 1,
      title: 'Kirim revisi proposal',
      note: 'Lampirkan bab 3',
      category: TaskCategory.education,
      date: '2026-12-10',
      time: '09:30',
    );

    testWidgets('menampilkan judul, waktu, dan kategori', (tester) async {
      await tester.pumpWidget(
        wrap(TaskTile(task: task, onToggle: (_) {}, onOpen: () {})),
      );

      expect(find.text('Kirim revisi proposal'), findsOneWidget);
      expect(
        find.text('09.30 · Pendidikan · Lampirkan bab 3'),
        findsOneWidget,
      );
    });

    testWidgets('kotak centang memanggil onToggle', (tester) async {
      bool? value;

      await tester.pumpWidget(
        wrap(TaskTile(task: task, onToggle: (next) => value = next, onOpen: () {})),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      expect(value, isTrue);
    });
  });
}
