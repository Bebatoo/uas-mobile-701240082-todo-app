import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uas_mobile_todo/config/theme/app_theme.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/screens/home_screen.dart';
import 'package:uas_mobile_todo/utils/helpers.dart';
import 'package:uas_mobile_todo/utils/task_category.dart';

class _FakeTaskRepository implements TaskRepository {
  _FakeTaskRepository(this.tasks);

  final List<Task> tasks;

  @override
  Future<List<Task>> getAllTasks() async => tasks;

  @override
  Future<void> addTask(Task task) async {}

  @override
  Future<void> updateTask(Task task) async {}

  @override
  Future<void> deleteTask(Task task) async {}
}

Task _task({required int id, required bool isCompleted, required String title}) {
  return Task(
    id: id,
    title: title,
    category: TaskCategory.work,
    date: Helpers.dateToIso(DateTime.now()),
    time: '09:00',
    isCompleted: isCompleted,
  );
}

Widget _app({TextScaler? textScaler}) {
  final scope = ProviderScope(
    overrides: [
      taskRepositoryProvider.overrideWithValue(
        _FakeTaskRepository([
          _task(id: 1, isCompleted: false, title: 'Kirim revisi proposal'),
          _task(id: 2, isCompleted: true, title: 'Balas surel dosen'),
        ]),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      builder: textScaler == null
          ? null
          : (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: child!,
            ),
      home: const HomeScreen(),
    ),
  );
  return scope;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting(Helpers.locale);
  });

  testWidgets('kepala halaman tidak menyisakan bidang kosong besar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final title = tester.getRect(find.text('todo'));
    final dateChip = tester.getRect(
      find.text(Helpers.formatFullDate(DateTime.now())),
    );
    final gap = dateChip.top - title.bottom;

    expect(gap, lessThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('daftar tugas tampil di bawah kepala halaman', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Kirim revisi proposal'), findsOneWidget);
    expect(find.text('Balas surel dosen'), findsOneWidget);
    expect(find.text('Belum selesai'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('tidak meluber di layar sempit dengan teks diperbesar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(textScaler: const TextScaler.linear(1.3)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
