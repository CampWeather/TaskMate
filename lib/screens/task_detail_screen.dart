import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/info_badge.dart';
import 'task_form_screen.dart';

/// Halaman detail tugas: info lengkap, jadwal, ubah status, edit, hapus.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int taskId;

  Future<void> _delete(BuildContext context, Task task) async {
    final vm = context.read<TaskViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final ok = await showConfirmDialog(
      context,
      title: 'Hapus tugas?',
      message: '"${task.title}" akan dihapus permanen.',
    );
    if (!ok) return;

    await vm.deleteTask(task.id!);
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Tugas dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();
    final task = vm.findById(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.delete_outline,
          title: 'Tugas tidak ditemukan',
          message: 'Tugas ini mungkin sudah dihapus.',
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TaskFormScreen(task: task),
            )),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, task),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                          radius: 6,
                          backgroundColor: AppColors.pick(task.projectColor)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(task.projectName ?? 'Tanpa proyek',
                            style: theme.textTheme.labelLarge),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(task.title,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      InfoBadge.priority(task.priority),
                      InfoBadge.status(task.status),
                      if (task.isOverdue)
                        InfoBadge(
                          label: 'Terlambat',
                          color: scheme.error,
                          icon: Icons.error_outline,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.account_tree_outlined,
                      color: AppColors.pick(task.divisionColor)),
                  title: const Text('Divisi'),
                  subtitle: Text(task.divisionName ?? 'Tanpa divisi'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('PIC'),
                  subtitle: Text(task.memberName ?? 'Belum ditentukan'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.play_circle_outline),
                  title: const Text('Mulai'),
                  subtitle: Text(Formatters.date(task.startDate)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.event,
                      color: task.isOverdue ? scheme.error : null),
                  title: const Text('Deadline'),
                  subtitle: Text(
                    '${Formatters.dateTime(task.deadline)}\n'
                    '${task.isDone ? 'Sudah selesai' : Formatters.relative(task.deadline)}',
                  ),
                  isThreeLine: true,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.timelapse),
                  title: const Text('Durasi terjadwal'),
                  subtitle: Text('${task.durationDays} hari'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Deskripsi', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                task.description.isEmpty
                    ? 'Tidak ada deskripsi.'
                    : task.description,
                style: task.description.isEmpty
                    ? theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant)
                    : theme.textTheme.bodyMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Ubah Status', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<TaskStatus>(
            showSelectedIcon: false,
            segments: TaskStatus.values
                .map((s) => ButtonSegment<TaskStatus>(
                      value: s,
                      label: Text(s.label),
                      icon: Icon(AppColors.statusIcon(s)),
                    ))
                .toList(),
            selected: {task.status},
            onSelectionChanged: (s) => vm.changeStatus(task, s.first),
          ),
          const SizedBox(height: 8),
          Text('Dibuat ${Formatters.dateTime(task.createdAt)}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
