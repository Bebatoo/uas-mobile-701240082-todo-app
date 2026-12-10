import 'package:flutter/material.dart';

/// Kategori tugas beserta label dan ikonnya.
///
/// Warna di sini bukan hiasan: tiap kategori memakai warna berbeda supaya
/// jenis tugas bisa dikenali sekilas dari ikon di daftar.
enum TaskCategory {
  work('Pekerjaan', Icons.work_outline, Color(0xFF8A5A1F)),
  personal('Pribadi', Icons.person_outline, Color(0xFF5B4B8A)),
  education('Pendidikan', Icons.school_outlined, Color(0xFF2F5DA8)),
  health('Kesehatan', Icons.favorite_border, Color(0xFFB03A4E)),
  home('Rumah', Icons.home_outlined, Color(0xFF2E7D5B)),
  shopping('Belanja', Icons.shopping_bag_outlined, Color(0xFFB4581F)),
  social('Sosial', Icons.groups_outlined, Color(0xFF7A5C3E)),
  travel('Perjalanan', Icons.flight_takeoff, Color(0xFFA24C86)),
  others('Lainnya', Icons.event_note_outlined, Color(0xFF5A6270));

  final String label;
  final IconData icon;
  final Color color;

  const TaskCategory(this.label, this.icon, this.color);

  /// Nama kategori disimpan di database, jadi pembacaan harus tahan
  /// terhadap nilai lama atau rusak.
  static TaskCategory fromName(String? name) {
    return TaskCategory.values.firstWhere(
      (category) => category.name == name,
      orElse: () => TaskCategory.others,
    );
  }
}
