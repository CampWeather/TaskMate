import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/info_badge.dart';
import '../widgets/section_card.dart';
import '../widgets/stat_charts.dart';
import '../widgets/task_card.dart';
import 'project_form_screen.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

/// Halaman detail proyek: periode, kesehatan, progres per divisi, daftar tugas.
class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final int projectId;

  Future<void> _delete(BuildContext context, Project project, int count) async {
    final projectVm = context.read<ProjectViewModel>();
    final taskVm = context.read<TaskViewModel>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final ok = await showConfirmDialog(
      context,
      title: 'Hapus proyek?',
      message: count == 0
          ? '"${project.name}" akan dihapus permanen.'
          : '"${project.name}" beserta $count tugasnya akan dihapus permanen.',
    );
    if (!ok) return;

    await projectVm.deleteProject(project.id!);
    await taskVm.loadTasks();
    navigator.pop();
    messenger.showSnackBar(
        SnackBar(content: Text('Proyek "${project.name}" dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final project = context.watch<ProjectViewModel>().findById(projectId);
    final taskVm = context.watch<TaskViewModel>();
    final teamVm = context.watch<TeamViewModel>();

    if (project == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.folder_off_outlined,
          title: 'Proyek tidak ditemukan',
          message: 'Proyek ini mungkin sudah dihapus.',
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = AppColors.pick(project.colorIndex);
    final progress = taskVm.progressOf(project);
    final tasks = taskVm.tasksOfProject(projectId);

    // Progres per divisi di dalam proyek ini.
    final divisionStats = [
      for (final d in teamVm.divisions)
        () {
          final list = tasks.where((t) => t.divisionId == d.id).toList();
          return (
            division: d,
            total: list.length,
            done: list.where((t) => t.isDone).length,
          );
        }(),
    ].where((e) => e.total > 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Proyek'),
        actions: [
          IconButton(
            tooltip: 'Edit proyek',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProjectFormScreen(project: project),
            )),
          ),
          IconButton(
            tooltip: 'Hapus proyek',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, project, tasks.length),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // ---------- Header ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(radius: 8, backgroundColor: color),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(project.name,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InfoBadge(
                    label: progress.health.label,
                    color: AppColors.health(progress.health),
                    icon: AppColors.healthIcon(progress.health),
                  ),
                  if (project.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(project.description),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.date_range,
                          size: 18, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${Formatters.range(project.startDate, project.endDate)}'
                          '\n${Formatters.daysLeft(project.endDate)}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ---------- Progres ----------
          SectionCard(
            title: 'Progres Proyek',
            subtitle: 'Bandingkan progres tugas dengan waktu yang sudah berjalan',
            child: Column(
              children: [
                ProgressLine(
                  label: 'Progres tugas',
                  value: progress.rate,
                  color: color,
                  trailing: '${(progress.rate * 100).round()}%',
                ),
                const SizedBox(height: 10),
                ProgressLine(
                  label: 'Waktu berjalan',
                  value: progress.timeRate,
                  color: scheme.outline,
                  trailing: '${(progress.timeRate * 100).round()}%',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Metric(label: 'Total', value: progress.total),
                    _Metric(
                        label: 'Proses',
                        value: progress.inProgress,
                        color: AppColors.status(TaskStatus.proses)),
                    _Metric(
                        label: 'Selesai',
                        value: progress.done,
                        color: AppColors.status(TaskStatus.selesai)),
                    _Metric(
                        label: 'Terlambat',
                        value: progress.overdue,
                        color: scheme.error),
                  ],
                ),
              ],
            ),
          ),

          // ---------- Progres per divisi ----------
          if (divisionStats.isNotEmpty)
            SectionCard(
              title: 'Progres per Divisi',
              child: Column(
                children: [
                  for (final s in divisionStats)
                    HorizontalBar(
                      total: s.total,
                      item: ChartItem(
                        label: '${s.division.name}  (${s.done}/${s.total})',
                        value: s.done,
                        color: AppColors.pick(s.division.colorIndex),
                      ),
                    ),
                ],
              ),
            ),

          // ---------- Daftar tugas ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Text('Tugas (${tasks.length})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Belum ada tugas di proyek ini.'),
            )
          else
            for (final t in tasks)
              TaskCard(
                task: t,
                showProject: false,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => TaskDetailScreen(taskId: t.id!),
                )),
                onToggleDone: (checked) => taskVm.changeStatus(
                  t,
                  checked == true ? TaskStatus.selesai : TaskStatus.belum,
                ),
              ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-project-detail',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => TaskFormScreen(initialProjectId: projectId),
        )),
        icon: const Icon(Icons.add_task),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.color});

  final String label;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text('$value',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold, color: color)),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
