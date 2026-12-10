import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import '../widgets/task_card.dart';
import 'task_detail_screen.dart';

/// Halaman Jadwal: tugas dikelompokkan berdasarkan kedekatan deadline.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _hideDone = true;

  Color _bucketColor(ScheduleBucket b, ColorScheme scheme) => switch (b) {
        ScheduleBucket.terlambat => scheme.error,
        ScheduleBucket.hariIni => const Color(0xFFF57C00),
        ScheduleBucket.besok => const Color(0xFFFBC02D),
        ScheduleBucket.mingguIni => scheme.primary,
        ScheduleBucket.mendatang => scheme.outline,
        ScheduleBucket.selesai => const Color(0xFF43A047),
      };

  IconData _bucketIcon(ScheduleBucket b) => switch (b) {
        ScheduleBucket.terlambat => Icons.error_outline,
        ScheduleBucket.hariIni => Icons.today,
        ScheduleBucket.besok => Icons.event,
        ScheduleBucket.mingguIni => Icons.date_range,
        ScheduleBucket.mendatang => Icons.upcoming_outlined,
        ScheduleBucket.selesai => Icons.check_circle_outline,
      };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final groups = vm.scheduleGroups(hideDone: _hideDone);

    final items = <Object>[];
    for (final g in groups) {
      items.add(g);
      items.addAll(g.tasks);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal & Deadline'),
        actions: [
          IconButton(
            tooltip: _hideDone
                ? 'Tampilkan tugas selesai'
                : 'Sembunyikan tugas selesai',
            icon: Icon(_hideDone ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _hideDone = !_hideDone),
          ),
        ],
      ),
      body: groups.isEmpty
          ? const EmptyState(
              icon: Icons.event_available,
              title: 'Jadwal kosong',
              message: 'Tidak ada tugas aktif. Semua pekerjaan tim beres! 🎉',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                if (item is TaskGroup) {
                  return GroupHeader(
                    title: item.title,
                    icon: _bucketIcon(item.bucket!),
                    color: _bucketColor(item.bucket!, scheme),
                    trailing: '${item.tasks.length} tugas',
                  );
                }
                final task = item as Task;
                return TaskCard(
                  task: task,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => TaskDetailScreen(taskId: task.id!),
                  )),
                  onToggleDone: (checked) => vm.changeStatus(
                    task,
                    checked == true ? TaskStatus.selesai : TaskStatus.belum,
                  ),
                );
              },
            ),
    );
  }
}
