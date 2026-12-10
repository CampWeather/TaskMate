import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/project_progress_card.dart';
import '../widgets/section_card.dart';
import '../widgets/stat_charts.dart';
import '../widgets/summary_card.dart';
import 'project_detail_screen.dart';
import 'settings_screen.dart';

/// Halaman Dashboard PM: progres keseluruhan, per proyek, divisi & anggota.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskVm = context.watch<TaskViewModel>();
    final projectVm = context.watch<ProjectViewModel>();
    final teamVm = context.watch<TeamViewModel>();
    final theme = Theme.of(context);
    final projects = projectVm.projects;

    Widget body;
    if (projectVm.isLoading && projects.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (projects.isEmpty) {
      body = const EmptyState(
        icon: Icons.rocket_launch_outlined,
        title: 'Belum ada proyek',
        message: 'Buat proyek pertama di tab "Proyek", lalu tambahkan '
            'anggota tim dan tugasnya.',
      );
    } else {
      // Beban kerja anggota: jumlah tugas aktif (belum selesai).
      final workloads = [
        for (final m in teamVm.members)
          (
            member: m,
            active: taskVm.tasksOfMember(m.id!).where((t) => !t.isDone).length
          ),
      ]..sort((a, b) => b.active.compareTo(a.active));
      final maxActive = workloads.isEmpty || workloads.first.active == 0
          ? 1
          : workloads.first.active;

      body = RefreshIndicator(
        onRefresh: () async {
          await projectVm.loadProjects();
          await teamVm.loadAll();
          await taskVm.loadTasks();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SummaryCard(
              total: taskVm.total,
              belum: taskVm.countByStatus(TaskStatus.belum),
              proses: taskVm.countByStatus(TaskStatus.proses),
              selesai: taskVm.countByStatus(TaskStatus.selesai),
              overdue: taskVm.overdueCount,
            ),
            const SizedBox(height: 16),
            Text('Progres Proyek',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            for (final p in projects)
              ProjectProgressCard(
                project: p,
                progress: taskVm.progressOf(p),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ProjectDetailScreen(projectId: p.id!),
                )),
              ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Progres per Divisi',
              subtitle: 'Tugas selesai dibanding total tugas divisi',
              child: teamVm.divisions.isEmpty
                  ? const Text('Belum ada divisi.')
                  : Column(
                      children: [
                        for (final d in teamVm.divisions)
                          () {
                            final list = taskVm.tasksOfDivision(d.id!);
                            final done = list.where((t) => t.isDone).length;
                            return HorizontalBar(
                              total: list.length,
                              item: ChartItem(
                                label: '${d.name}  ($done/${list.length})',
                                value: done,
                                color: AppColors.pick(d.colorIndex),
                              ),
                            );
                          }(),
                      ],
                    ),
            ),
            SectionCard(
              title: 'Status Tugas',
              child: SimpleBarChart(
                items: TaskStatus.values
                    .map((s) => ChartItem(
                          label: s.label,
                          value: taskVm.countByStatus(s),
                          color: AppColors.status(s),
                        ))
                    .toList(),
              ),
            ),
            SectionCard(
              title: 'Tugas per Prioritas',
              child: Column(
                children: TaskPriority.values.reversed
                    .map((p) => HorizontalBar(
                          total: taskVm.total,
                          item: ChartItem(
                            label: p.label,
                            value: taskVm.countByPriority(p),
                            color: AppColors.priority(p),
                          ),
                        ))
                    .toList(),
              ),
            ),
            SectionCard(
              title: 'Beban Kerja Anggota',
              subtitle: 'Jumlah tugas aktif (belum selesai) per orang',
              child: workloads.isEmpty
                  ? const Text('Belum ada anggota tim.')
                  : Column(
                      children: [
                        for (final w in workloads)
                          HorizontalBar(
                            total: maxActive,
                            item: ChartItem(
                              label: w.member.name,
                              value: w.active,
                              color: AppColors.pick(w.member.divisionColor),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TaskMate PM',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text('Pantau pengerjaan tim', style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: body,
    );
  }
}
