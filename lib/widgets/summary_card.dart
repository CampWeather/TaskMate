import 'package:material_ui/material_ui.dart';

/// Kartu ringkasan progres tugas di Dashboard.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.total,
    required this.belum,
    required this.proses,
    required this.selesai,
    required this.overdue,
    this.title = 'Progres Keseluruhan',
  });

  final int total;
  final int belum;
  final int proses;
  final int selesai;
  final int overdue;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rate = total == 0 ? 0.0 : selesai / total;
    final onColor = scheme.onPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: onColor.withAlpha(210))),
                    Text('${(rate * 100).round()}% selesai',
                        style: theme.textTheme.headlineSmall?.copyWith(
                            color: onColor, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Icon(Icons.insights_rounded, color: onColor, size: 36),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 8,
              backgroundColor: onColor.withAlpha(60),
              valueColor: AlwaysStoppedAnimation<Color>(onColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(label: 'Total', value: total, color: onColor),
              _Stat(label: 'Belum', value: belum, color: onColor),
              _Stat(label: 'Proses', value: proses, color: onColor),
              _Stat(label: 'Selesai', value: selesai, color: onColor),
            ],
          ),
          if (overdue > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 18, color: scheme.onErrorContainer),
                  const SizedBox(width: 6),
                  Text('$overdue tugas melewati deadline',
                      style: TextStyle(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text('$value',
              style: theme.textTheme.titleLarge
                  ?.copyWith(color: color, fontWeight: FontWeight.bold)),
          Text(label,
              style:
                  theme.textTheme.bodySmall?.copyWith(color: color.withAlpha(210))),
        ],
      ),
    );
  }
}
