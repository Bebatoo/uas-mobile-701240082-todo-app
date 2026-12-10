import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/providers/providers.dart';

/// Sumber tunggal perubahan daftar tugas.
///
/// Setiap operasi tulis mengembalikan pesan kegagalan, atau `null` kalau
/// berhasil. Pemanggil cukup menampilkan pesan itu apa adanya, sehingga
/// lapisan UI tidak perlu menebak isi error dari database.
class TaskNotifier extends StateNotifier<TaskState> {
  TaskNotifier(this._repository) : super(const TaskState()) {
    loadTasks();
  }

  final TaskRepository _repository;

  Future<void> loadTasks() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final tasks = await _repository.getAllTasks();
      state = state.copyWith(tasks: tasks, isLoading: false);
    } on TaskRepositoryException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    } catch (error) {
      debugPrint('loadTasks: $error');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Daftar tugas tidak bisa dimuat.',
      );
    }
  }

  Future<String?> createTask(Task task) async {
    return _write(() => _repository.addTask(task));
  }

  Future<String?> updateTask(Task task) async {
    return _write(() => _repository.updateTask(task));
  }

  Future<String?> deleteTask(Task task) async {
    return _write(() => _repository.deleteTask(task));
  }

  Future<String?> toggleCompleted(Task task) async {
    return _write(
      () => _repository.updateTask(
        task.copyWith(isCompleted: !task.isCompleted),
      ),
    );
  }

  Future<String?> _write(Future<void> Function() action) async {
    try {
      await action();
      await loadTasks();
      return null;
    } on TaskRepositoryException catch (error) {
      return error.message;
    } catch (error) {
      debugPrint('write: $error');
      return 'Perubahan tidak tersimpan. Coba lagi.';
    }
  }
}
