import 'package:material_ui/material_ui.dart';

import '../models/project_progress.dart';
import '../models/task.dart';

class AppColors {
  AppColors._();

  /// Palet untuk label proyek & divisi.
  static const List<Color> palette = [
    Color(0xFF6750A4),
    Color(0xFF0B8457),
    Color(0xFF1E88E5),
    Color(0xFFF57C00),
    Color(0xFFD81B60),
    Color(0xFF00897B),
    Color(0xFF8D6E63),
    Color(0xFF546E7A),
  ];

  static const Color neutral = Color(0xFF90A4AE);

  static Color pick(int? index) =>
      index == null ? neutral : palette[index % palette.length];

  static Color priority(TaskPriority p) => switch (p) {
        TaskPriority.rendah => const Color(0xFF43A047),
        TaskPriority.sedang => const Color(0xFFFB8C00),
        TaskPriority.tinggi => const Color(0xFFE53935),
      };

  static Color status(TaskStatus s) => switch (s) {
        TaskStatus.belum => const Color(0xFF78909C),
        TaskStatus.proses => const Color(0xFF1E88E5),
        TaskStatus.selesai => const Color(0xFF43A047),
      };

  static IconData statusIcon(TaskStatus s) => switch (s) {
        TaskStatus.belum => Icons.radio_button_unchecked,
        TaskStatus.proses => Icons.timelapse,
        TaskStatus.selesai => Icons.check_circle,
      };

  static Color health(ProjectHealth h) => switch (h) {
        ProjectHealth.belumMulai => const Color(0xFF78909C),
        ProjectHealth.onTrack => const Color(0xFF43A047),
        ProjectHealth.berisiko => const Color(0xFFFB8C00),
        ProjectHealth.terlambat => const Color(0xFFE53935),
        ProjectHealth.selesai => const Color(0xFF1E88E5),
      };

  static IconData healthIcon(ProjectHealth h) => switch (h) {
        ProjectHealth.belumMulai => Icons.schedule,
        ProjectHealth.onTrack => Icons.trending_up,
        ProjectHealth.berisiko => Icons.warning_amber_rounded,
        ProjectHealth.terlambat => Icons.error_outline,
        ProjectHealth.selesai => Icons.verified,
      };
}
