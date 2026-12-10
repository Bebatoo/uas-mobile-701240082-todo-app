import 'package:flutter/material.dart';

/// Umpan balik singkat dan dialog konfirmasi yang dipakai di banyak layar.
@immutable
class AppAlerts {
  const AppAlerts._();

  static void showMessage(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: colors.onInverseSurface),
          ),
          backgroundColor: colors.inverseSurface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  static void showError(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: colors.onErrorContainer),
          ),
          backgroundColor: colors.errorContainer,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// Mengembalikan `true` hanya kalau pengguna menekan tombol hapus.
  static Future<bool> confirmDelete(
    BuildContext context, {
    required String taskTitle,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus tugas?'),
          content: Text(
            '"$taskTitle" akan dihapus dari daftar dan tidak bisa dikembalikan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}
