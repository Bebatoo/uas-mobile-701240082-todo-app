import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uas_mobile_todo/config/config.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/providers/providers.dart';
import 'package:uas_mobile_todo/utils/utils.dart';
import 'package:uas_mobile_todo/widgets/widgets.dart';

/// Daftar tugas untuk satu tanggal, dipisah antara yang belum dan sudah
/// selesai.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static Widget builder(BuildContext context, GoRouterState state) =>
      const HomeScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final selectedDate = ref.watch(selectedDateProvider);
    final taskState = ref.watch(tasksProvider);

    final dayTasks = taskState.tasks
        .where((task) => task.isOnDate(selectedDate))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final pending = dayTasks.where((task) => !task.isCompleted).toList();
    final completed = dayTasks.where((task) => task.isCompleted).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteLocation.taskForm),
        icon: const Icon(Icons.add),
        label: const Text('Tambah tugas'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(tasksProvider.notifier).loadTasks(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 208,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              surfaceTintColor: Colors.transparent,
              titleSpacing: 20,
              title: const Text('Tugas Saya'),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _DayHeader(
                  date: selectedDate,
                  completed: completed.length,
                  total: dayTasks.length,
                  onPickDate: () => _pickDate(context, ref, selectedDate),
                  onBackToToday: () => ref
                      .read(selectedDateProvider.notifier)
                      .state = DateUtils.dateOnly(DateTime.now()),
                ),
              ),
            ),
            ..._buildBody(context, ref, taskState, pending, completed),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBody(
    BuildContext context,
    WidgetRef ref,
    TaskState taskState,
    List<Task> pending,
    List<Task> completed,
  ) {
    final isFirstLoad = taskState.isLoading && taskState.tasks.isEmpty;
    final hasError = taskState.errorMessage != null && taskState.tasks.isEmpty;

    if (isFirstLoad) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.storage_rounded,
            title: 'Daftar tugas gagal dimuat',
            message: taskState.errorMessage!,
            actionLabel: 'Coba lagi',
            onAction: () => ref.read(tasksProvider.notifier).loadTasks(),
          ),
        ),
      ];
    }

    if (pending.isEmpty && completed.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.event_available_outlined,
            title: 'Belum ada tugas',
            message: 'Tidak ada tugas untuk tanggal ini. '
                'Tambahkan tugas supaya hari Anda punya rencana.',
            actionLabel: 'Tambah tugas',
            onAction: () => context.push(RouteLocation.taskForm),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        sliver: SliverToBoxAdapter(
          child: SectionHeader(title: 'Belum selesai', count: pending.length),
        ),
      ),
      if (pending.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: EmptyState(
              compact: true,
              icon: Icons.check_circle_outline,
              title: 'Semua tugas sudah selesai',
              message: 'Tidak ada tugas yang menunggu untuk tanggal ini.',
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: pending.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = pending[index];
              return TaskTile(
                task: task,
                onOpen: () => TaskDetailsSheet.show(context, task),
                onToggle: (_) => _toggle(context, ref, task),
              );
            },
          ),
        ),
      if (completed.isNotEmpty) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'Selesai', count: completed.length),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: completed.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = completed[index];
              return TaskTile(
                task: task,
                onOpen: () => TaskDetailsSheet.show(context, task),
                onToggle: (_) => _toggle(context, ref, task),
              );
            },
          ),
        ),
      ],
      // Ruang supaya tugas terakhir tidak tertutup tombol tambah.
      const SliverToBoxAdapter(child: SizedBox(height: 96)),
    ];
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, Task task) async {
    final error = await ref.read(tasksProvider.notifier).toggleCompleted(task);
    if (!context.mounted) return;
    if (error != null) {
      AppAlerts.showError(context, error);
      return;
    }
    AppAlerts.showMessage(
      context,
      task.isCompleted ? 'Tugas dikembalikan ke daftar' : 'Tugas selesai',
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedDate,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal',
    );
    if (picked == null) return;
    ref.read(selectedDateProvider.notifier).state = DateUtils.dateOnly(picked);
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.date,
    required this.completed,
    required this.total,
    required this.onPickDate,
    required this.onBackToToday,
  });

  final DateTime date;
  final int completed;
  final int total;
  final VoidCallback onPickDate;
  final VoidCallback onBackToToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final topInset = MediaQuery.paddingOf(context).top;
    final isToday = Helpers.isSameDay(date, DateTime.now());
    final progress = total == 0 ? 0.0 : completed / total;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, topInset + kToolbarHeight + 8, 20, 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Material(
                    color: colors.onPrimary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: onPickDate,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: colors.onPrimary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                Helpers.formatFullDate(date),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: texts.labelLarge?.copyWith(
                                  color: colors.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (!isToday) ...[
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: onBackToToday,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onPrimary,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Hari ini'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              Helpers.progressLabel(completed, total),
              style: texts.bodyMedium?.copyWith(
                color: colors.onPrimary.withValues(alpha: 0.92),
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: colors.onPrimary.withValues(alpha: 0.24),
                valueColor: AlwaysStoppedAnimation<Color>(colors.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
