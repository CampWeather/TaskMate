import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../utils/app_colors.dart';

/// Label kecil berwarna untuk prioritas / status.
class InfoBadge extends StatelessWidget {
  const InfoBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory InfoBadge.priority(TaskPriority p, {Key? key}) => InfoBadge(
        key: key,
        label: p.label,
        color: AppColors.priority(p),
        icon: Icons.flag,
      );

  factory InfoBadge.status(TaskStatus s, {Key? key}) => InfoBadge(
        key: key,
        label: s.label,
        color: AppColors.status(s),
        icon: AppColors.statusIcon(s),
      );

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(38),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
