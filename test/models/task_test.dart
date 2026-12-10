import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_todo/data/models/task.dart';
import 'package:uas_mobile_todo/utils/task_category.dart';

void main() {
  const task = Task(
    id: 3,
    title: 'Kirim revisi proposal',
    note: 'Lampirkan bab 3',
    category: TaskCategory.education,
    date: '2026-12-10',
    time: '09:30',
    isCompleted: false,
  );

  group('Task.toJson', () {
    test('menyimpan status selesai sebagai 0 atau 1', () {
      expect(task.toJson()['isCompleted'], 0);
      expect(task.copyWith(isCompleted: true).toJson()['isCompleted'], 1);
    });

    test('menyimpan kategori sebagai nama enum', () {
      expect(task.toJson()['category'], 'education');
    });
  });

  group('Task.fromJson', () {
    test('membaca kembali data yang ditulis toJson', () {
      final result = Task.fromJson(task.toJson());

      expect(result.id, 3);
      expect(result.title, 'Kirim revisi proposal');
      expect(result.note, 'Lampirkan bab 3');
      expect(result.category, TaskCategory.education);
      expect(result.date, '2026-12-10');
      expect(result.time, '09:30');
      expect(result.isCompleted, isFalse);
    });

    test('jatuh ke kategori Lainnya kalau nama kategori tidak dikenal', () {
      final result = Task.fromJson({
        'id': 1,
        'title': 'Tugas lama',
        'note': '',
        'category': 'kategori_yang_tidak_ada',
        'date': '2026-12-10',
        'time': '08:00',
        'isCompleted': 0,
      });

      expect(result.category, TaskCategory.others);
    });

    test('memakai nilai aman saat kolom teks kosong', () {
      final result = Task.fromJson({
        'id': 2,
        'title': null,
        'note': null,
        'category': null,
        'date': null,
        'time': null,
        'isCompleted': null,
      });

      expect(result.title, isEmpty);
      expect(result.note, isEmpty);
      expect(result.category, TaskCategory.others);
      expect(result.isCompleted, isFalse);
    });
  });

  group('Task.isOnDate', () {
    test('benar untuk hari yang sama', () {
      expect(task.isOnDate(DateTime(2026, 12, 10, 23, 59)), isTrue);
    });

    test('salah untuk hari yang berbeda', () {
      expect(task.isOnDate(DateTime(2026, 12, 11)), isFalse);
    });
  });

  group('Task.copyWith', () {
    test('hanya mengubah kolom yang diberikan', () {
      final updated = task.copyWith(isCompleted: true);

      expect(updated.title, task.title);
      expect(updated.isCompleted, isTrue);
      expect(updated.id, task.id);
    });
  });
}
