import 'package:flutter/foundation.dart' show immutable;

/// Nama kolom tabel `tasks`. Dipakai oleh model dan datasource supaya
/// penulisan nama kolom tidak tersebar sebagai string lepas.
@immutable
class TaskKeys {
  const TaskKeys._();

  static const String id = 'id';
  static const String title = 'title';
  static const String note = 'note';
  static const String category = 'category';
  static const String date = 'date';
  static const String time = 'time';
  static const String isCompleted = 'isCompleted';
}
