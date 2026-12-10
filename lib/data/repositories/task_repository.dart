import 'package:uas_mobile_todo/data/data.dart';

/// Kegagalan saat mengakses penyimpanan, dengan pesan yang aman ditampilkan
/// ke pengguna.
class TaskRepositoryException implements Exception {
  const TaskRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class TaskRepository {
  Future<List<Task>> getAllTasks();

  Future<void> addTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> deleteTask(Task task);
}
