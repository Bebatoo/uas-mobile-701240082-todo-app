import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uas_mobile_todo/config/config.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/providers/providers.dart';
import 'package:uas_mobile_todo/services/services.dart';
import 'package:uas_mobile_todo/utils/utils.dart';
import 'package:uas_mobile_todo/widgets/reminder_sheet.dart';

/// Rincian satu tugas beserta aksi ubah, tandai selesai, dan hapus.
class TaskDetailsSheet extends ConsumerWidget {
  const TaskDetailsSheet({super.key, required this.task});

  final Task task;

  static Future<void> show(BuildContext context, Task task) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TaskDetailsSheet(task: task),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final texts = context.texts;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: task.category.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(task.category.icon, color: task.category.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: texts.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${task.category.label} · '
                          '${task.isCompleted ? 'Selesai' : 'Belum selesai'}',
                          style: texts.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _DetailRow(
                icon: Icons.event_outlined,
                text: Helpers.formatFullDate(Helpers.isoToDate(task.date)),
              ),
              const SizedBox(height: 10),
              _DetailRow(
                icon: Icons.schedule,
                text: Helpers.formatTimeIso(task.time),
              ),
              if (task.note.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Catatan',
                  style: texts.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  task.note,
                  style: texts.bodyMedium?.copyWith(height: 1.45),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _edit(context),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Ubah'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _toggle(context, ref),
                      icon: Icon(
                        task.isCompleted
                            ? Icons.undo_rounded
                            : Icons.check_rounded,
                        size: 18,
                      ),
                      label: Text(
                        task.isCompleted ? 'Batalkan' : 'Selesai',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (!task.isCompleted) ...[
                FilledButton.tonalIcon(
                  onPressed: () => _setReminder(context, ref),
                  icon: const Icon(Icons.notifications_none, size: 18),
                  label: const Text('Ingatkan saya'),
                ),
                const SizedBox(height: 4),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _delete(context, ref),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  style: TextButton.styleFrom(foregroundColor: colors.error),
                  label: const Text('Hapus tugas'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _edit(BuildContext context) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(RouteLocation.taskForm, extra: task);
  }

  Future<void> _setReminder(BuildContext context, WidgetRef ref) async {
    final option = await ReminderSheet.show(context);
    if (option == null || !context.mounted) return;

    final error = await ref
        .read(notificationServiceProvider)
        .scheduleTaskReminder(task: task, option: option);
    if (!context.mounted) return;

    if (error != null) {
      AppAlerts.showError(context, error);
      return;
    }

    final at = Helpers.formatTime(
      TimeOfDay.fromDateTime(DateTime.now().add(option.duration)),
    );
    AppAlerts.showMessage(context, 'Pengingat dipasang untuk pukul $at');
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final error = await ref.read(tasksProvider.notifier).toggleCompleted(task);
    if (!context.mounted) return;

    if (error != null) {
      AppAlerts.showError(context, error);
      return;
    }

    if (!task.isCompleted) {
      // Tugas yang sudah selesai tidak perlu pengingat lagi.
      await ref.read(notificationServiceProvider).cancelTaskReminder(task.id);
      if (!context.mounted) return;
    }

    AppAlerts.showMessage(
      context,
      task.isCompleted ? 'Tugas dikembalikan ke daftar' : 'Tugas selesai',
    );
    Navigator.of(context).pop();
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppAlerts.confirmDelete(
      context,
      taskTitle: task.title,
    );
    if (!confirmed || !context.mounted) return;

    final error = await ref.read(tasksProvider.notifier).deleteTask(task);
    if (error == null) {
      await ref.read(notificationServiceProvider).cancelTaskReminder(task.id);
    }
    if (!context.mounted) return;

    if (error != null) {
      AppAlerts.showError(context, error);
      return;
    }

    AppAlerts.showMessage(context, 'Tugas dihapus');
    Navigator.of(context).pop();
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Icon(icon, size: 18, color: colors.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: context.texts.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
