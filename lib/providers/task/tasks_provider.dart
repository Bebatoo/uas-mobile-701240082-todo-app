import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/providers/providers.dart';

final tasksProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier(ref.watch(taskRepositoryProvider));
});
