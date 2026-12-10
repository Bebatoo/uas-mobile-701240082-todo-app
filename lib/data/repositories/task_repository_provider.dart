import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uas_mobile_todo/data/data.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskDatasourceProvider));
});
