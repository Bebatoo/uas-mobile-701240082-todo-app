import 'package:flutter/material.dart';

/// Pintasan akses theme dan ukuran layar dari [BuildContext].
extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => theme.colorScheme;

  TextTheme get texts => theme.textTheme;

  Size get screenSize => MediaQuery.sizeOf(this);
}
