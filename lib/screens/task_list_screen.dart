import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_card.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_sheet.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

/// Halaman daftar tugas tim: cari, filter, dan kelompokkan.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openForm() {
    if (context.read<ProjectViewModel>().projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Buat proyek terlebih dahulu di tab "Proyek"')));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TaskFormScreen()),
    );
  }

  void _openDetail(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TaskDetailScreen(taskId: task.id!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas Tim'),
        actions: [
          IconButton(
            tooltip: 'Filter & kelompok',
            onPressed: () => showTaskFilterSheet(context),
            icon: Badge(
              isLabelVisible: vm.activeFilterCount > 0,
              label: Text('${vm.activeFilterCount}'),
              child: const Icon(Icons.filter_list),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: vm.setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Cari tugas, proyek, divisi, atau PIC...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: vm.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          vm.setQuery('');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                _statusChip(vm, null, 'Semua', vm.total),
                for (final s in TaskStatus.values)
                  _statusChip(vm, s, s.label, vm.countByStatus(s)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.workspaces_outline,
                    size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Dikelompokkan: ${vm.grouping.label}'
                    '${vm.activeFilterCount > 0 ? ' • ${vm.activeFilterCount} filter aktif' : ''}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                if (vm.activeFilterCount > 0)
                  TextButton(
                    onPressed: vm.clearFilters,
                    child: const Text('Reset filter'),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildList(vm)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-task',
        onPressed: _openForm,
        icon: const Icon(Icons.add_task),
        label: const Text('Tambah Tugas'),
      ),
    );
  }

  Widget _statusChip(
      TaskViewModel vm, TaskStatus? status, String label, int count) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label ($count)'),
        selected: vm.statusFilter == status,
        onSelected: (_) => vm.setStatusFilter(status),
      ),
    );
  }

  Widget _buildList(TaskViewModel vm) {
    if (vm.isLoading && vm.total == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    final groups = vm.groupedTasks;
    if (groups.isEmpty) {
      final searching = vm.query.isNotEmpty ||
          vm.statusFilter != null ||
          vm.activeFilterCount > 0;
      return EmptyState(
        icon: searching ? Icons.search_off : Icons.assignment_outlined,
        title: searching ? 'Tugas tidak ditemukan' : 'Belum ada tugas',
        message: searching
            ? 'Coba kata kunci atau filter lain.'
            : 'Tekan "Tambah Tugas" untuk membagi pekerjaan ke tim.',
      );
    }

    // Ratakan grup menjadi [header, tugas, tugas, header, ...]
    final items = <Object>[];
    for (final g in groups) {
      items.add(g);
      items.addAll(g.tasks);
    }

    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: vm.loadTasks,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        itemCount: items.length,
        itemBuilder: (itemContext, i) {
          final item = items[i];
          if (item is TaskGroup) {
            final color = item.priority != null
                ? AppColors.priority(item.priority!)
                : AppColors.pick(item.colorIndex);
            return GroupHeader(
              title: item.title,
              color: color,
              trailing: '${item.doneCount}/${item.tasks.length} selesai',
            );
          }

          final task = item as Task;
          return Dismissible(
            key: ValueKey('task-${task.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.only(right: 20),
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
            ),
            confirmDismiss: (_) => showConfirmDialog(
              context,
              title: 'Hapus tugas?',
              message: '"${task.title}" akan dihapus permanen.',
            ),
            onDismissed: (_) {
              vm.deleteTask(task.id!);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tugas dihapus')),
              );
            },
            child: TaskCard(
              task: task,
              onTap: () => _openDetail(task),
              onToggleDone: (checked) => vm.changeStatus(
                task,
                checked == true ? TaskStatus.selesai : TaskStatus.belum,
              ),
            ),
          );
        },
      ),
    );
  }
}
