import 'package:material_ui/material_ui.dart';

class ChartItem {
  const ChartItem({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;
}

/// Grafik batang vertikal sederhana (tanpa library tambahan).
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({super.key, required this.items, this.height = 160});

  final List<ChartItem> items;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = items.fold<int>(0, (m, e) => e.value > m ? e.value : m);

    return SizedBox(
      height: height + 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final item in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${item.value}',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: maxValue == 0 ? 0 : item.value / maxValue,
                      ),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) => Container(
                        height: (height - 24) * v + 4,
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(item.label, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Batang horizontal dengan label dan jumlah.
class HorizontalBar extends StatelessWidget {
  const HorizontalBar({super.key, required this.item, required this.total});

  final ChartItem item;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.label,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Text('${item.value}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : item.value / total,
              minHeight: 10,
              color: item.color,
              backgroundColor: item.color.withAlpha(40),
            ),
          ),
        ],
      ),
    );
  }
}
