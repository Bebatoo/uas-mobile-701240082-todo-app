import 'package:equatable/equatable.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

/// Satu tugas pada daftar.
///
/// [date] disimpan sebagai `yyyy-MM-dd` dan [time] sebagai `HH:mm` supaya
/// keduanya bisa dibandingkan dan diurutkan tanpa parsing bahasa.
class Task extends Equatable {
  const Task({
    this.id,
    required this.title,
    this.note = '',
    required this.category,
    required this.date,
    required this.time,
    this.isCompleted = false,
  });

  final int? id;
  final String title;
  final String note;
  final TaskCategory category;
  final String date;
  final String time;
  final bool isCompleted;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      TaskKeys.id: id,
      TaskKeys.title: title,
      TaskKeys.note: note,
      TaskKeys.category: category.name,
      TaskKeys.date: date,
      TaskKeys.time: time,
      TaskKeys.isCompleted: isCompleted ? 1 : 0,
    };
  }

  factory Task.fromJson(Map<String, Object?> map) {
    return Task(
      id: map[TaskKeys.id] as int?,
      title: (map[TaskKeys.title] as String?) ?? '',
      note: (map[TaskKeys.note] as String?) ?? '',
      category: TaskCategory.fromName(map[TaskKeys.category] as String?),
      date: (map[TaskKeys.date] as String?) ?? Helpers.dateToIso(DateTime.now()),
      time: (map[TaskKeys.time] as String?) ?? '08:00',
      isCompleted: (map[TaskKeys.isCompleted] as int? ?? 0) == 1,
    );
  }

  bool isOnDate(DateTime day) => Helpers.isSameDay(Helpers.isoToDate(date), day);

  DateTime get scheduledAt {
    final day = Helpers.isoToDate(date);
    final parsedTime = Helpers.parseTime(time);
    return DateTime(day.year, day.month, day.day, parsedTime.hour, parsedTime.minute);
  }

  Task copyWith({
    int? id,
    String? title,
    String? note,
    TaskCategory? category,
    String? date,
    String? time,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [id, title, note, category, date, time, isCompleted];
}
