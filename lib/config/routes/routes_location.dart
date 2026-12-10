import 'package:flutter/foundation.dart' show immutable;

/// Alamat halaman, dikumpulkan di satu tempat supaya tidak ada string rute
/// yang ditulis ulang di layar.
@immutable
class RouteLocation {
  const RouteLocation._();

  static const String home = '/';
  static const String taskForm = '/tugas';
}
