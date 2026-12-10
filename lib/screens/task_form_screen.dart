import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uas_mobile_todo/data/data.dart';
import 'package:uas_mobile_todo/providers/providers.dart';
import 'package:uas_mobile_todo/utils/utils.dart';
import 'package:uas_mobile_todo/widgets/widgets.dart';

/// Form tambah dan ubah tugas. Satu layar dipakai untuk dua mode supaya
/// aturan validasi dan susunan isian tidak terduplikasi.
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.task});

  final Task? task;

  static Widget builder(BuildContext context, GoRouterState state) {
    final extra = state.extra;
    return TaskFormScreen(task: extra is Task ? extra : null);
  }

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late DateTime _date;
  late TimeOfDay _time;
  late TaskCategory _category;
  bool _isSaving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _noteController = TextEditingController(text: task?.note ?? '');
    _date = task == null
        ? DateUtils.dateOnly(DateTime.now())
        : Helpers.isoToDate(task.date);
    _time = task == null ? TimeOfDay.now() : Helpers.parseTime(task.time);
    _category = task?.category ?? TaskCategory.personal;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah tugas' : 'Tugas baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            LabeledField(
              label: 'Judul tugas',
              child: TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Misal: Kirim revisi proposal',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tugas wajib diisi';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 22),
            LabeledField(
              label: 'Kategori',
              child: CategoryPicker(
                selected: _category,
                onChanged: (category) => setState(() => _category = category),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Tanggal',
                    child: _PickerField(
                      icon: Icons.calendar_today_outlined,
                      value: Helpers.formatShortDate(_date),
                      onTap: _pickDate,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabeledField(
                    label: 'Waktu',
                    child: _PickerField(
                      icon: Icons.schedule,
                      value: Helpers.formatTime(_time),
                      onTap: _pickTime,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            LabeledField(
              label: 'Catatan',
              helper: 'Opsional, misal rincian atau tautan yang dibutuhkan.',
              child: TextFormField(
                controller: _noteController,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  hintText: 'Tambahkan catatan',
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : Text(_isEditing ? 'Simpan perubahan' : 'Simpan tugas'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal tugas',
    );
    if (picked == null) return;
    setState(() => _date = DateUtils.dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Pilih waktu tugas',
    );
    if (picked == null) return;
    setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final task = Task(
      id: widget.task?.id,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
      category: _category,
      date: Helpers.dateToIso(_date),
      time: Helpers.timeToIso(_time),
      isCompleted: widget.task?.isCompleted ?? false,
    );

    final notifier = ref.read(tasksProvider.notifier);
    final error = _isEditing
        ? await notifier.updateTask(task)
        : await notifier.createTask(task);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      AppAlerts.showError(context, error);
      return;
    }

    AppAlerts.showMessage(
      context,
      _isEditing ? 'Perubahan disimpan' : 'Tugas ditambahkan',
    );
    context.pop();
  }
}

/// Isian yang membuka pemilih tanggal atau waktu saat ditekan.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 18),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: const Icon(Icons.arrow_drop_down, size: 20),
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.texts.bodyLarge,
        ),
      ),
    );
  }
}
