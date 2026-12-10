import 'project.dart';
import 'task.dart';

/// Kondisi kesehatan proyek untuk Project Manager.
enum ProjectHealth {
  belumMulai('Belum Mulai'),
  onTrack('On Track'),
  berisiko('Berisiko'),
  terlambat('Lewat Deadline'),
  selesai('Selesai');

  const ProjectHealth(this.label);
  final String label;
}

/// Ringkasan progres satu proyek.
class ProjectProgress {
  const ProjectProgress({
    required this.total,
    required this.done,
    required this.inProgress,
    required this.overdue,
    required this.timeRate,
    required this.health,
  });

  final int total;
  final int done;
  final int inProgress;
  final int overdue;

  /// Persentase waktu proyek yang sudah berjalan (0..1).
  final double timeRate;
  final ProjectHealth health;

  /// Persentase tugas selesai (0..1).
  double get rate => total == 0 ? 0 : done / total;

  /// Aturan:
  /// - semua tugas selesai → Selesai
  /// - lewat tanggal akhir → Lewat Deadline
  /// - belum tanggal mulai → Belum Mulai
  /// - ada tugas terlambat ATAU progres tertinggal >15% dari waktu → Berisiko
  /// - selain itu → On Track
  factory ProjectProgress.compute(
    Project project,
    Iterable<Task> tasks, {
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final list = tasks.where((t) => t.projectId == project.id).toList();
    final total = list.length;
    final done = list.where((t) => t.isDone).length;
    final inProgress = list.where((t) => t.status == TaskStatus.proses).length;
    final overdue =
        list.where((t) => !t.isDone && t.deadline.isBefore(n)).length;

    final start = project.startDate;
    final end = project.endOfLastDay;
    final span = end.difference(start).inMinutes;
    final double timeRate;
    if (span <= 0) {
      timeRate = n.isBefore(start) ? 0 : 1;
    } else {
      timeRate =
          (n.difference(start).inMinutes / span).clamp(0.0, 1.0).toDouble();
    }

    final rate = total == 0 ? 0.0 : done / total;
    final ProjectHealth health;
    if (total > 0 && done == total) {
      health = ProjectHealth.selesai;
    } else if (n.isAfter(end)) {
      health = ProjectHealth.terlambat;
    } else if (n.isBefore(start)) {
      health = ProjectHealth.belumMulai;
    } else if (overdue > 0 || rate + 0.15 < timeRate) {
      health = ProjectHealth.berisiko;
    } else {
      health = ProjectHealth.onTrack;
    }

    return ProjectProgress(
      total: total,
      done: done,
      inProgress: inProgress,
      overdue: overdue,
      timeRate: timeRate,
      health: health,
    );
  }
}
