import 'package:flutter/material.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

/// Satu baris tugas: ikon kategori, judul, waktu, dan kotak centang.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onOpen,
  });

  final Task task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final isDone = task.isCompleted;
    final subtitleColor = colors.onSurfaceVariant;

    return Material(
      color: colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: task.category.color.withValues(
                    alpha: isDone ? 0.08 : 0.14,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  task.category.icon,
                  size: 20,
                  color: task.category.color.withValues(
                    alpha: isDone ? 0.45 : 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: texts.bodyLarge?.copyWith(
                        fontWeight: isDone ? FontWeight.w400 : FontWeight.w600,
                        color: isDone ? subtitleColor : colors.onSurface,
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                        decorationColor: subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 14, color: subtitleColor),
                        const SizedBox(width: 4),
                        Text(
                          Helpers.formatTimeIso(task.time),
                          style: texts.bodySmall?.copyWith(color: subtitleColor),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          task.category.label,
                          style: texts.bodySmall?.copyWith(color: subtitleColor),
                        ),
                        if (task.note.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              task.note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: texts.bodySmall?.copyWith(
                                color: subtitleColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 48,
                height: 48,
                child: Checkbox(
                  value: task.isCompleted,
                  onChanged: (value) => onToggle(value ?? false),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  semanticLabel: isDone
                      ? 'Tandai ${task.title} belum selesai'
                      : 'Tandai ${task.title} selesai',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
