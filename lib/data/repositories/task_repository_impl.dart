import 'package:uas_mobile_todo/data/data.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._datasource);

  final TaskDatasource _datasource;

  @override
  Future<List<Task>> getAllTasks() async {
    try {
      return await _datasource.getAllTasks();
    } catch (error) {
      throw TaskRepositoryException('Gagal membaca daftar tugas ($error)');
    }
  }

  @override
  Future<void> addTask(Task task) async {
    try {
      await _datasource.insertTask(task);
    } catch (error) {
      throw TaskRepositoryException('Gagal menyimpan tugas ($error)');
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    if (task.id == null) {
      throw const TaskRepositoryException('Tugas belum tersimpan');
    }
    try {
      await _datasource.updateTask(task);
    } catch (error) {
      throw TaskRepositoryException('Gagal memperbarui tugas ($error)');
    }
  }

  @override
  Future<void> deleteTask(Task task) async {
    final id = task.id;
    if (id == null) {
      throw const TaskRepositoryException('Tugas belum tersimpan');
    }
    try {
      await _datasource.deleteTask(id);
    } catch (error) {
      throw TaskRepositoryException('Gagal menghapus tugas ($error)');
    }
  }
}
