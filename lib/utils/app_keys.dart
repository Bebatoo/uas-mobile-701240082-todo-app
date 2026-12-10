import 'package:flutter/foundation.dart' show immutable;

/// Nama-nama tetap yang dipakai di seluruh aplikasi.
@immutable
class AppKeys {
  const AppKeys._();

  static const String dbName = 'uas_todo.db';
  static const String dbTable = 'tasks';
}
