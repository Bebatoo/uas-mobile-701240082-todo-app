import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Fungsi bantu format tanggal dan waktu.
///
/// Tanggal disimpan di database dalam bentuk ISO (`yyyy-MM-dd`) dan waktu
/// dalam bentuk 24 jam (`HH:mm`). Format tampilan baru dibuat saat dirender,
/// sehingga data tetap bisa diurutkan dan dibandingkan tanpa bergantung
/// pada bahasa perangkat.
@immutable
class Helpers {
  const Helpers._();

  static const String _isoDatePattern = 'yyyy-MM-dd';
  static const String locale = 'id_ID';

  static String dateToIso(DateTime date) =>
      DateFormat(_isoDatePattern).format(date);

  static DateTime isoToDate(String value) =>
      DateTime.tryParse(value) ?? DateTime.now();

  static String timeToIso(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  static TimeOfDay parseTime(String value) {
    final parts = value.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (hour == null || minute == null) {
      return const TimeOfDay(hour: 8, minute: 0);
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  static String formatFullDate(DateTime date) =>
      DateFormat('EEEE, d MMMM y', locale).format(date);

  static String formatShortDate(DateTime date) =>
      DateFormat('d MMM y', locale).format(date);

  static String formatTime(TimeOfDay time) =>
      DateFormat.Hm(locale).format(DateTime(2000, 1, 1, time.hour, time.minute));

  static String formatTimeIso(String isoTime) => formatTime(parseTime(isoTime));

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Teks ringkas jumlah tugas untuk kepala halaman.
  static String progressLabel(int completed, int total) {
    if (total == 0) return 'Belum ada tugas';
    return '$completed dari $total tugas selesai';
  }
}
