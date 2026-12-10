import 'package:flutter/material.dart';
import 'package:uas_mobile_todo/utils/utils.dart';

/// Pemilih kategori berbentuk chip, dipakai di form tugas.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TaskCategory selected;
  final ValueChanged<TaskCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TaskCategory.values.map((category) {
        final isSelected = category == selected;
        return ChoiceChip(
          selected: isSelected,
          onSelected: (_) => onChanged(category),
          selectedColor: colors.secondaryContainer,
          avatar: Icon(
            category.icon,
            size: 18,
            color: isSelected ? colors.onSecondaryContainer : category.color,
          ),
          label: Text(category.label),
          labelStyle: context.texts.labelLarge?.copyWith(
            color: isSelected ? colors.onSecondaryContainer : colors.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        );
      }).toList(),
    );
  }
}
