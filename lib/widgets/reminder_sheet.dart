import 'package:flutter/material.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

/// Pilihan jeda pengingat. Menutup diri sendiri dengan pilihan yang diketuk.
class ReminderSheet extends StatelessWidget {
  const ReminderSheet({super.key});

  static Future<ReminderOption?> show(BuildContext context) {
    return showModalBottomSheet<ReminderOption>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ReminderSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ingatkan saya',
                style: texts.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Notifikasi muncul setelah jeda berikut, walaupun aplikasi '
                'sedang ditutup.',
                style: texts.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              ...ReminderOption.values.map(
                (option) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.schedule, color: colors.primary),
                  title: Text(option.label),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: colors.onSurfaceVariant,
                  ),
                  onTap: () => Navigator.of(context).pop(option),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
