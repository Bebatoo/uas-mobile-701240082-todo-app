import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uas_mobile_todo/utils/helpers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(Helpers.locale);
  });

  group('tanggal', () {
    test('dateToIso menulis format yang bisa dibaca DateTime.parse', () {
      expect(Helpers.dateToIso(DateTime(2026, 2, 9)), '2026-02-09');
      expect(DateTime.parse('2026-02-09'), DateTime(2026, 2, 9));
    });

    test('isoToDate mengembalikan tanggal yang sama', () {
      expect(Helpers.isoToDate('2026-02-09'), DateTime(2026, 2, 9));
    });

    test('isoToDate memakai hari ini saat nilai rusak', () {
      final today = DateTime.now();
      expect(Helpers.isSameDay(Helpers.isoToDate('bukan tanggal'), today), isTrue);
    });

    test('formatFullDate memakai nama bulan Indonesia', () {
      expect(
        Helpers.formatFullDate(DateTime(2026, 12, 10)),
        'Kamis, 10 Desember 2026',
      );
    });
  });

  group('waktu', () {
    test('timeToIso selalu dua digit', () {
      expect(Helpers.timeToIso(const TimeOfDay(hour: 7, minute: 5)), '07:05');
    });

    test('parseTime membaca kembali timeToIso', () {
      final time = Helpers.parseTime('17:45');

      expect(time.hour, 17);
      expect(time.minute, 45);
    });

    test('parseTime memakai 08.00 saat nilai rusak', () {
      final time = Helpers.parseTime('jam makan siang');

      expect(time.hour, 8);
      expect(time.minute, 0);
    });
  });

  group('progressLabel', () {
    test('menyebut jumlah selesai dan total', () {
      expect(Helpers.progressLabel(2, 5), '2 dari 5 tugas selesai');
    });

    test('memakai kalimat sendiri saat belum ada tugas', () {
      expect(Helpers.progressLabel(0, 0), 'Belum ada tugas');
    });
  });
}
