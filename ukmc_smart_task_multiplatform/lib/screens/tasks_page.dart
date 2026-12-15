import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../controllers/task_controller.dart';
import '../models/task_item.dart';
import '../widgets/task_form_dialog.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key, required this.controller});

  final TaskController controller;

  void _showResult(
    BuildContext context,
    TaskMutationResult result,
    String successMessage,
  ) {
    final String message = switch (result) {
      TaskMutationResult.success => successMessage,
      TaskMutationResult.refreshFailed =>
        controller.mutationError ?? 'Perubahan tersimpan. Muat ulang data.',
      TaskMutationResult.failed =>
        controller.mutationError ?? 'Perubahan gagal diproses.',
      TaskMutationResult.busy => 'Operasi lain sedang berjalan.',
      TaskMutationResult.unavailable =>
        'Muat ulang data sebelum melakukan perubahan.',
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm(BuildContext context, {TaskItem? task}) async {
    if (!controller.canMutate) {
      return;
    }

    final TaskMutationResult? result = await showTaskFormDialog(
      context: context,
      controller: controller,
      task: task,
    );

    if (!context.mounted || result == null) {
      return;
    }

    _showResult(
      context,
      result,
      task == null
          ? 'Tugas berhasil ditambahkan.'
          : 'Tugas berhasil diperbarui.',
    );
  }

  Future<void> _changeStatus(
    BuildContext context,
    TaskItem task,
    bool value,
  ) async {
    final TaskMutationResult result = await controller.setDone(
      id: task.id,
      done: value,
    );

    if (!context.mounted) {
      return;
    }

    _showResult(
      context,
      result,
      value ? 'Tugas ditandai selesai.' : 'Tugas dibuka kembali.',
    );
  }

  Future<void> _confirmDelete(BuildContext context, TaskItem task) async {
    if (!controller.canMutate) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus tugas?'),
          content: Text(
            'Tugas "${task.title}" akan dihapus '
            'secara permanen.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              key: const Key('confirm-delete-task'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final TaskMutationResult result = await controller.deleteTask(task.id);

    if (!context.mounted) {
      return;
    }

    _showResult(context, result, 'Tugas berhasil dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<TaskItem> tasks = controller.filteredTasks;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool twoColumns =
            constraints.maxWidth >= AppConfig.taskColumnsBreakpoint;

        final double contentWidth = (constraints.maxWidth - 32)
            .clamp(0.0, double.infinity)
            .toDouble();

        final double cardWidth = twoColumns
            ? (contentWidth - 12) / 2
            : contentWidth;

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await controller.refresh();
                },
                child: ListView(
                  key: const Key('tasks-scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Daftar tugas',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.hasLoaded
                          ? '${controller.totalCount} tugas '
                                'tersimpan'
                          : 'Data tugas belum tersedia',
                    ),
                    const SizedBox(height: 20),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final TaskFilter filter in TaskFilter.values)
                          FilterChip(
                            key: ValueKey<String>('filter-${filter.name}'),
                            label: Text(filter.label),
                            selected: controller.filter == filter,
                            onSelected: (_) {
                              controller.setFilter(filter);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (!controller.hasLoaded)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: controller.isLoading
                              ? const CircularProgressIndicator()
                              : const Text(
                                  'Data belum berhasil dimuat. '
                                  'Gunakan tombol refresh.',
                                  textAlign: TextAlign.center,
                                ),
                        ),
                      )
                    else if (tasks.isEmpty)
                      _EmptyTasks(filter: controller.filter)
                    else
                      Wrap(
                        key: ValueKey<String>(
                          twoColumns ? 'tasks-two-columns' : 'tasks-one-column',
                        ),
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final TaskItem task in tasks)
                            SizedBox(
                              width: cardWidth,
                              child: _TaskCard(
                                key: ValueKey<int>(task.id),
                                task: task,
                                enabled: controller.canMutate,
                                onEdit: () {
                                  _openForm(context, task: task);
                                },
                                onDelete: () {
                                  _confirmDelete(context, task);
                                },
                                onStatusChanged: (value) {
                                  _changeStatus(context, task, value);
                                },
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    key: const Key('add-task-button'),
                    onPressed: controller.canMutate
                        ? () => _openForm(context)
                        : null,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah tugas'),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.filter});

  final TaskFilter filter;

  @override
  Widget build(BuildContext context) {
    final String message = switch (filter) {
      TaskFilter.all => 'Belum ada tugas',
      TaskFilter.incomplete => 'Tidak ada tugas yang belum selesai',
      TaskFilter.completed => 'Belum ada tugas yang selesai',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (filter == TaskFilter.all)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Tambahkan tugas pertama kamu.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    super.key,
    required this.task,
    required this.enabled,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  final TaskItem task;

  final bool enabled;

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  final ValueChanged<bool> onStatusChanged;

  Color _priorityColor() {
    return switch (task.priority) {
      TaskPriority.low => const Color(0xFF356859),
      TaskPriority.medium => const Color(0xFF805600),
      TaskPriority.high => const Color(0xFFB42318),
    };
  }

  String _formatDeadline() {
    final DateTime? date = task.deadlineDate;

    if (date == null) {
      return 'Tanpa deadline';
    }

    final String day = date.day.toString().padLeft(2, '0');

    final String month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color priorityColor = _priorityColor();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  key: ValueKey<String>('task-done-${task.id}'),
                  value: task.done,
                  onChanged: enabled
                      ? (value) {
                          if (value != null) {
                            onStatusChanged(value);
                          }
                        }
                      : null,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  key: ValueKey<String>('task-menu-${task.id}'),
                  enabled: enabled,
                  tooltip: 'Opsi tugas',
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Hapus'),
                    ),
                  ],
                ),
              ],
            ),

            if (task.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Text(
                  task.note,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(
                      task.priority.label,
                      style: TextStyle(color: priorityColor),
                    ),
                  ),
                  Chip(
                    avatar: const Icon(Icons.calendar_today, size: 16),
                    label: Text(_formatDeadline()),
                  ),
                  if (task.isOverdue)
                    Chip(
                      label: Text(
                        'Terlambat',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Text(
                task.done ? 'Selesai' : 'Belum selesai',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
