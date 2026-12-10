import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'task_detail_screen.dart';

/// Halaman pemantauan satu anggota: ringkasan & daftar tugasnya.
class MemberTasksScreen extends StatelessWidget {
  const MemberTasksScreen({super.key, required this.memberId});

  final int memberId;

  @override
  Widget build(BuildContext context) {
    final member = context.watch<TeamViewModel>().findMember(memberId);
    final taskVm = context.watch<TaskViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Anggota tidak ditemukan',
          message: 'Anggota ini mungkin sudah dihapus.',
        ),
      );
    }

    final tasks = taskVm.tasksOfMember(memberId);
    final active = tasks.where((t) => !t.isDone).length;
    final done = tasks.length - active;
    final overdue = tasks.where((t) => t.isOverdue).length;

    return Scaffold(
      appBar: AppBar(title: Text(member.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.pick(member.divisionColor),
                    foregroundColor: Colors.white,
                    child: Text(member.initials,
                        style: const TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(height: 8),
                  Text(member.name,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  Text(
                    [
                      if (member.role.isNotEmpty) member.role,
                      member.divisionName ?? 'Tanpa divisi',
                    ].join(' • '),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Stat(label: 'Aktif', value: active),
                      _Stat(
                          label: 'Selesai',
                          value: done,
                          color: AppColors.status(TaskStatus.selesai)),
                      _Stat(
                          label: 'Terlambat',
                          value: overdue,
                          color: scheme.error),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada tugas untuk anggota ini.')),
            )
          else
            for (final t in tasks)
              TaskCard(
                task: t,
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
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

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
