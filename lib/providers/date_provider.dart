import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tanggal yang sedang dilihat di halaman utama. Hanya dipakai untuk
/// penyaringan tampilan; tanggal tugas yang sedang diisi ada di form.
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateUtils.dateOnly(DateTime.now());
});
