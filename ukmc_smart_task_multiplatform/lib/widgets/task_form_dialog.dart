import 'package:material_ui/material_ui.dart';

import '../controllers/task_controller.dart';
import '../models/task_item.dart';

Future<TaskMutationResult?> showTaskFormDialog({
  required BuildContext context,
  required TaskController controller,
  TaskItem? task,
}) {
  return showDialog<TaskMutationResult>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return TaskFormDialog(controller: controller, task: task);
    },
  );
}

class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({super.key, required this.controller, this.task});

  final TaskController controller;
  final TaskItem? task;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  late TaskPriority _priority;

  String? _deadline;
  String? _error;

  bool _saving = false;

  bool _submissionBlocked = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');

    _noteController = TextEditingController(text: widget.task?.note ?? '');

    _priority = widget.task?.priority ?? TaskPriority.medium;

    _deadline = widget.task?.deadline;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();

    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final DateTime initialDate = _deadline == null
        ? DateTime.now()
        : DateTime.parse(_deadline!);

    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1000, 1, 1),
      lastDate: DateTime(9999, 12, 31),
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _deadline = TaskItem.formatDate(selected);
    });
  }

  Future<void> _submit() async {
    if (_saving || _submissionBlocked || !widget.controller.canMutate) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _saving = true;
      _error = null;
    });

    final TaskMutationResult result;

    if (_isEditing) {
      result = await widget.controller.updateTask(
        id: widget.task!.id,
        title: _titleController.text,
        note: _noteController.text,
        priority: _priority,
        deadline: _deadline,
      );
    } else {
      result = await widget.controller.createTask(
        title: _titleController.text,
        note: _noteController.text,
        priority: _priority,
        deadline: _deadline,
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _saving = false;
    });

    if (result == TaskMutationResult.success ||
        result == TaskMutationResult.refreshFailed) {
      Navigator.of(context).pop(result);
      return;
    }

    setState(() {
      _error =
          widget.controller.mutationError ??
          'Operasi tidak dapat diproses saat ini.';

      _submissionBlocked =
          widget.controller.needsRefresh || !widget.controller.canMutate;
    });
  }

  String? _validateTitle(String? value) {
    final String title = value?.trim() ?? '';

    if (title.isEmpty) {
      return 'Judul wajib diisi.';
    }

    if (title.runes.length > 255) {
      return 'Judul maksimal 255 karakter.';
    }

    return null;
  }

  String? _validateNote(String? value) {
    if ((value ?? '').trim().runes.length > 10000) {
      return 'Catatan maksimal 10000 karakter.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(_isEditing ? 'Edit tugas' : 'Tambah tugas'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const Key('task-title-input'),
                  controller: _titleController,
                  enabled: !_saving,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 255,
                  validator: _validateTitle,
                  decoration: const InputDecoration(
                    labelText: 'Judul tugas',
                    hintText: 'Masukkan judul tugas',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('task-note-input'),
                  controller: _noteController,
                  enabled: !_saving,
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  validator: _validateNote,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                    hintText: 'Catatan tambahan (opsional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Priority', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                DropdownButton<TaskPriority>(
                  key: const Key('task-priority-input'),
                  isExpanded: true,
                  value: _priority,
                  items: [
                    for (final TaskPriority priority in TaskPriority.values)
                      DropdownMenuItem<TaskPriority>(
                        value: priority,
                        child: Text(priority.label),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _priority = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 20),
                Text('Deadline', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('task-deadline-input'),
                        onPressed: _saving ? null : _selectDeadline,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(_deadline ?? 'Pilih tanggal'),
                      ),
                    ),
                    if (_deadline != null)
                      IconButton(
                        key: const Key('clear-deadline'),
                        tooltip: 'Hapus deadline',
                        onPressed: _saving
                            ? null
                            : () {
                                setState(() {
                                  _deadline = null;
                                });
                              },
                        icon: const Icon(Icons.clear),
                      ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  if (_submissionBlocked)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Tutup form dan muat ulang data. '
                        'Periksa hasil perubahan sebelum '
                        'mengirim ulang.',
                      ),
                    ),
                ],
                if (_saving) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const Key('cancel-task-form'),
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('save-task-form'),
            onPressed: _saving || _submissionBlocked ? null : _submit,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
