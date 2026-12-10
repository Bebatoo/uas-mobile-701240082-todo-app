import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/providers/task/task_notifier.dart';
import 'package:uas_mobile_todo/utils/task_category.dart';

class _FakeTaskRepository implements TaskRepository {
  _FakeTaskRepository([List<Task>? initial]) : _tasks = [...?initial];

  final List<Task> _tasks;
  int _nextId = 1;
  bool failWrites = false;

  @override
  Future<List<Task>> getAllTasks() async => List<Task>.from(_tasks);

  @override
  Future<void> addTask(Task task) async {
    if (failWrites) throw const TaskRepositoryException('database penuh');
    _tasks.add(task.copyWith(id: _nextId++));
  }

  @override
  Future<void> updateTask(Task task) async {
    if (failWrites) throw const TaskRepositoryException('database penuh');
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index >= 0) _tasks[index] = task;
  }

  @override
  Future<void> deleteTask(Task task) async {
    if (failWrites) throw const TaskRepositoryException('database penuh');
    _tasks.removeWhere((item) => item.id == task.id);
  }
}

Task _task({int? id, bool isCompleted = false}) {
  return Task(
    id: id,
    title: 'Tugas $id',
    category: TaskCategory.personal,
    date: '2026-12-10',
    time: '08:00',
    isCompleted: isCompleted,
  );
}

void main() {
  group('TaskNotifier', () {
    test('memuat tugas saat dibuat', () async {
      final notifier = TaskNotifier(
        _FakeTaskRepository([_task(id: 1), _task(id: 2)]),
      );
      await notifier.loadTasks();

      expect(notifier.state.tasks, hasLength(2));
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.errorMessage, isNull);
    });

    test('createTask menambah tugas dan mengembalikan null', () async {
      final notifier = TaskNotifier(_FakeTaskRepository());
      await notifier.loadTasks();

      final error = await notifier.createTask(_task());

      expect(error, isNull);
      expect(notifier.state.tasks, hasLength(1));
      expect(notifier.state.tasks.single.id, 1);
    });

    test('toggleCompleted membalik status selesai', () async {
      final notifier = TaskNotifier(_FakeTaskRepository([_task(id: 1)]));
      await notifier.loadTasks();

      await notifier.toggleCompleted(notifier.state.tasks.single);

      expect(notifier.state.tasks.single.isCompleted, isTrue);
      expect(notifier.state.completed, hasLength(1));
      expect(notifier.state.pending, isEmpty);
    });

    test('deleteTask menghapus tugas dari daftar', () async {
      final notifier = TaskNotifier(_FakeTaskRepository([_task(id: 1)]));
      await notifier.loadTasks();

      final error = await notifier.deleteTask(notifier.state.tasks.single);

      expect(error, isNull);
      expect(notifier.state.tasks, isEmpty);
    });

    test('mengembalikan pesan kegagalan saat penyimpanan gagal', () async {
      final repository = _FakeTaskRepository()..failWrites = true;
      final notifier = TaskNotifier(repository);
      await notifier.loadTasks();

      final error = await notifier.createTask(_task());

      expect(error, contains('database penuh'));
      expect(notifier.state.tasks, isEmpty);
    });

    test('menyimpan pesan saat daftar gagal dibaca', () async {
      final notifier = TaskNotifier(_BrokenRepository());
      await notifier.loadTasks();

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.errorMessage, contains('gagal membaca'));
    });
  });
}

class _BrokenRepository implements TaskRepository {
  @override
  Future<List<Task>> getAllTasks() async {
    throw const TaskRepositoryException('gagal membaca dari database');
  }

  @override
  Future<void> addTask(Task task) async {}

  @override
  Future<void> deleteTask(Task task) async {}

  @override
  Future<void> updateTask(Task task) async {}
}
