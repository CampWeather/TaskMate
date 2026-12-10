import 'package:material_ui/material_ui.dart';

import '../models/project.dart';
import '../models/project_progress.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import 'info_badge.dart';
import 'section_card.dart';

/// Kartu ringkas proyek: periode, status kesehatan, progres tugas vs waktu.
class ProjectProgressCard extends StatelessWidget {
  const ProjectProgressCard({
    super.key,
    required this.project,
    required this.progress,
    this.onTap,
  });

  final Project project;
  final ProjectProgress progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = AppColors.pick(project.colorIndex);
    final percent = (progress.rate * 100).round();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          InfoBadge(
                            label: progress.health.label,
                            color: AppColors.health(progress.health),
                            icon: AppColors.healthIcon(progress.health),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.date_range,
                              size: 14, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${Formatters.range(project.startDate, project.endDate)}'
                              ' • ${Formatters.daysLeft(project.endDate)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ProgressLine(
                        label: 'Progres tugas',
                        value: progress.rate,
                        color: color,
                        trailing:
                            '$percent% • ${progress.done}/${progress.total}',
                      ),
                      const SizedBox(height: 8),
                      ProgressLine(
                        label: 'Waktu berjalan',
                        value: progress.timeRate,
                        color: scheme.outline,
                        trailing: '${(progress.timeRate * 100).round()}%',
                      ),
                      if (progress.overdue > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${progress.overdue} tugas melewati deadline',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error, fontWeight: FontWeight.w600),
                        ),
                      ],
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
