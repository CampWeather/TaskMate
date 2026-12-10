import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/team_viewmodel.dart';
import 'form_fields.dart';

Future<void> showTaskFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const TaskFilterSheet(),
  );
}

/// Bottom sheet: filter proyek/divisi/prioritas + pilihan pengelompokan.
class TaskFilterSheet extends StatelessWidget {
  const TaskFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();
    final projects = context.watch<ProjectViewModel>().projects;
    final divisions = context.watch<TeamViewModel>().divisions;
    final theme = Theme.of(context);

    final projectValue =
        projects.any((p) => p.id == vm.projectFilter) ? vm.projectFilter : null;
    final divisionValue = divisions.any((d) => d.id == vm.divisionFilter)
        ? vm.divisionFilter
        : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text('Filter & Kelompok',
                        style: theme.textTheme.titleLarge)),
                TextButton(
                  onPressed: vm.activeFilterCount == 0 ? null : vm.clearFilters,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LabeledDropdown<int?>(
              label: 'Proyek',
              hint: 'Semua proyek',
              icon: Icons.folder_outlined,
              value: projectValue,
              items: [
                const DropdownMenuItem<int?>(
                    value: null, child: Text('Semua proyek')),
                for (final p in projects)
                  DropdownMenuItem<int?>(
                    value: p.id,
                    child: ColorDotLabel(
                        text: p.name, color: AppColors.pick(p.colorIndex)),
                  ),
              ],
              onChanged: vm.setProjectFilter,
            ),
            const SizedBox(height: 12),
            LabeledDropdown<int?>(
              label: 'Divisi',
              hint: 'Semua divisi',
              icon: Icons.account_tree_outlined,
              value: divisionValue,
              items: [
                const DropdownMenuItem<int?>(
                    value: null, child: Text('Semua divisi')),
                for (final d in divisions)
                  DropdownMenuItem<int?>(
                    value: d.id,
                    child: ColorDotLabel(
                        text: d.name, color: AppColors.pick(d.colorIndex)),
                  ),
              ],
              onChanged: vm.setDivisionFilter,
            ),
            const SizedBox(height: 12),
            LabeledDropdown<TaskPriority?>(
              label: 'Prioritas',
              hint: 'Semua prioritas',
              icon: Icons.flag_outlined,
              value: vm.priorityFilter,
              items: [
                const DropdownMenuItem<TaskPriority?>(
                    value: null, child: Text('Semua prioritas')),
                for (final p in TaskPriority.values.reversed)
                  DropdownMenuItem<TaskPriority?>(
                    value: p,
                    child: ColorDotLabel(
                        text: p.label, color: AppColors.priority(p)),
                  ),
              ],
              onChanged: vm.setPriorityFilter,
            ),
            const SizedBox(height: 20),
            Text('Kelompokkan berdasarkan', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final g in TaskGrouping.values)
                  ChoiceChip(
                    label: Text(g.label),
                    selected: vm.grouping == g,
                    onSelected: (_) => vm.setGrouping(g),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}
