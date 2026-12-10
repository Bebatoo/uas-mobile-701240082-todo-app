import 'package:equatable/equatable.dart';
import 'package:uas_mobile_todo/data/data.dart';

/// Kondisi daftar tugas: isi, status muat, dan pesan kegagalan terakhir.
class TaskState extends Equatable {
  const TaskState({
    this.tasks = const [],
    this.isLoading = true,
    this.errorMessage,
  });

  final List<Task> tasks;
  final bool isLoading;
  final String? errorMessage;

  List<Task> get pending => tasks.where((task) => !task.isCompleted).toList();

  List<Task> get completed => tasks.where((task) => task.isCompleted).toList();

  TaskState copyWith({
    List<Task>? tasks,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [tasks, isLoading, errorMessage];
}
