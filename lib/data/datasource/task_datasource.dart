import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

/// Akses langsung ke tabel `tasks` di SQLite.
class TaskDatasource {
  TaskDatasource._();

  static final TaskDatasource _instance = TaskDatasource._();

  factory TaskDatasource() => _instance;

  Database? _database;

  Future<Database> get database async => _database ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, AppKeys.dbName),
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppKeys.dbTable} (
        ${TaskKeys.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${TaskKeys.title} TEXT NOT NULL,
        ${TaskKeys.note} TEXT NOT NULL DEFAULT '',
        ${TaskKeys.category} TEXT NOT NULL,
        ${TaskKeys.date} TEXT NOT NULL,
        ${TaskKeys.time} TEXT NOT NULL,
        ${TaskKeys.isCompleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    // id dikosongkan supaya SQLite memberi nomor baru, bukan menimpa baris lain.
    final values = task.toJson()..remove(TaskKeys.id);
    return db.insert(
      AppKeys.dbTable,
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final rows = await db.query(
      AppKeys.dbTable,
      orderBy: '${TaskKeys.date} ASC, ${TaskKeys.time} ASC',
    );
    return rows.map(Task.fromJson).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return db.update(
      AppKeys.dbTable,
      task.toJson(),
      where: '${TaskKeys.id} = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(
      AppKeys.dbTable,
      where: '${TaskKeys.id} = ?',
      whereArgs: [id],
    );
  }
}
