import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import 'info_badge.dart';

/// Item tugas: judul, proyek • divisi, PIC, deadline, dan badge.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onToggleDone,
    this.showProject = true,
  });

  final Task task;
  final VoidCallback? onTap;
  final ValueChanged<bool?>? onToggleDone;
  final bool showProject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stripe = AppColors.pick(task.divisionColor);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    final deadlineColor =
        task.isOverdue ? scheme.error : scheme.onSurfaceVariant;
    final deadlineText = task.isDone
        ? 'Deadline ${Formatters.shortDateTime(task.deadline)}'
        : '${Formatters.shortDateTime(task.deadline)} • ${Formatters.relative(task.deadline)}';
    final subtitle = [
      if (showProject) task.projectName ?? 'Tanpa proyek',
      task.divisionName ?? 'Tanpa divisi',
    ].join(' • ');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: stripe),
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 4),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Checkbox(value: task.isDone, onChanged: onToggleDone),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration:
                              task.isDone ? TextDecoration.lineThrough : null,
                          color: task.isDone ? scheme.onSurfaceVariant : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted),
                      const SizedBox(height: 6),
                      _IconLine(
                        icon: Icons.person_outline,
                        text: task.memberName ?? 'Belum ada PIC',
                        style: muted,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 2),
                      _IconLine(
                        icon: task.isOverdue
                            ? Icons.warning_amber_rounded
                            : Icons.schedule,
                        text: deadlineText,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: deadlineColor),
                        color: deadlineColor,
                      ),
                      const SizedBox(height: 8),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    required this.color,
    this.style,
  });

  final IconData icon;
  final String text;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(text,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    );
  }
}
