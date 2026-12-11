import 'package:flutter/foundation.dart';

import '../data/notification_service.dart';
import '../data/task_repository.dart';
import '../models/project.dart';
import '../models/project_progress.dart';
import '../models/task.dart';

/// Cara mengelompokkan daftar tugas.
enum TaskGrouping {
  none('Tanpa Grup'),
  divisi('Divisi'),
  prioritas('Prioritas'),
  proyek('Proyek'),
  pic('PIC');

  const TaskGrouping(this.label);
  final String label;
}

/// Bagian pada halaman Jadwal.
enum ScheduleBucket {
  terlambat('Terlambat'),
  hariIni('Hari Ini'),
  besok('Besok'),
  mingguIni('7 Hari ke Depan'),
  mendatang('Mendatang'),
  selesai('Selesai');

  const ScheduleBucket(this.label);
  final String label;
}

/// Satu kelompok tugas (untuk tampilan berkelompok).
class TaskGroup {
  const TaskGroup({
    required this.title,
    required this.tasks,
    this.colorIndex,
    this.priority,
    this.bucket,
  });

  final String title;
  final List<Task> tasks;
  final int? colorIndex;
  final TaskPriority? priority;
  final ScheduleBucket? bucket;

  int get doneCount => tasks.where((t) => t.isDone).length;
}

/// ViewModel tugas: daftar, filter, pengelompokan, jadwal & statistik.
class TaskViewModel extends ChangeNotifier {
  TaskViewModel({TaskRepository? repository})
      : _repo = repository ?? TaskRepository();

  final TaskRepository _repo;

  List<Task> _tasks = [];
  bool _isLoading = false;

  TaskStatus? _statusFilter;
  int? _projectFilter;
  int? _divisionFilter;
  TaskPriority? _priorityFilter;
  String _query = '';
  TaskGrouping _grouping = TaskGrouping.divisi;

  bool get isLoading => _isLoading;
  List<Task> get allTasks => List.unmodifiable(_tasks);
  TaskStatus? get statusFilter => _statusFilter;
  int? get projectFilter => _projectFilter;
  int? get divisionFilter => _divisionFilter;
  TaskPriority? get priorityFilter => _priorityFilter;
  String get query => _query;
  TaskGrouping get grouping => _grouping;

  int get activeFilterCount => [_projectFilter, _divisionFilter, _priorityFilter]
      .where((e) => e != null)
      .length;

  // ================= Daftar & filter =================

  List<Task> get filteredTasks {
    final q = _query.trim().toLowerCase();
    final result = _tasks.where((t) {
      if (_statusFilter != null && t.status != _statusFilter) return false;
      if (_projectFilter != null && t.projectId != _projectFilter) return false;
      if (_divisionFilter != null && t.divisionId != _divisionFilter) {
        return false;
      }
      if (_priorityFilter != null && t.priority != _priorityFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          (t.projectName ?? '').toLowerCase().contains(q) ||
          (t.divisionName ?? '').toLowerCase().contains(q) ||
          (t.memberName ?? '').toLowerCase().contains(q);
    }).toList();
    result.sort(compareTasks);
    return result;
  }

  /// Belum selesai dulu, lalu deadline terdekat, lalu prioritas tertinggi.
  static int compareTasks(Task a, Task b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
    final byDeadline = a.deadline.compareTo(b.deadline);
    if (byDeadline != 0) return byDeadline;
    return b.priority.index.compareTo(a.priority.index);
  }

  List<TaskGroup> get groupedTasks {
    final tasks = filteredTasks;
    if (tasks.isEmpty) return [];
    return switch (_grouping) {
      TaskGrouping.none => [TaskGroup(title: 'Semua Tugas', tasks: tasks)],
      TaskGrouping.prioritas => [
          for (final p in TaskPriority.values.reversed)
            if (tasks.any((t) => t.priority == p))
              TaskGroup(
                title: 'Prioritas ${p.label}',
                priority: p,
                tasks: tasks.where((t) => t.priority == p).toList(),
              ),
        ],
      TaskGrouping.divisi => _groupBy(tasks,
          (t) => t.divisionName ?? 'Tanpa divisi', (t) => t.divisionColor),
      TaskGrouping.proyek => _groupBy(
          tasks, (t) => t.projectName ?? 'Tanpa proyek', (t) => t.projectColor),
      TaskGrouping.pic => _groupBy(
          tasks, (t) => t.memberName ?? 'Belum ada PIC', (t) => t.divisionColor),
    };
  }

  List<TaskGroup> _groupBy(
    List<Task> tasks,
    String Function(Task) keyOf,
    int? Function(Task) colorOf,
  ) {
    final map = <String, List<Task>>{};
    final colors = <String, int?>{};
    for (final t in tasks) {
      final key = keyOf(t);
      map.putIfAbsent(key, () => []).add(t);
      colors[key] ??= colorOf(t);
    }
    final keys = map.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      for (final k in keys)
        TaskGroup(title: k, colorIndex: colors[k], tasks: map[k]!),
    ];
  }

  // ================= Jadwal =================

  List<TaskGroup> scheduleGroups({bool hideDone = true, DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));
    final weekEnd = today.add(const Duration(days: 8));

    final buckets = {for (final b in ScheduleBucket.values) b: <Task>[]};
    for (final t in _tasks) {
      final ScheduleBucket bucket;
      if (t.isDone) {
        if (hideDone) continue;
        bucket = ScheduleBucket.selesai;
      } else if (t.deadline.isBefore(n)) {
        bucket = ScheduleBucket.terlambat;
      } else if (t.deadline.isBefore(tomorrow)) {
        bucket = ScheduleBucket.hariIni;
      } else if (t.deadline.isBefore(dayAfter)) {
        bucket = ScheduleBucket.besok;
      } else if (t.deadline.isBefore(weekEnd)) {
        bucket = ScheduleBucket.mingguIni;
      } else {
        bucket = ScheduleBucket.mendatang;
      }
      buckets[bucket]!.add(t);
    }

    return [
      for (final e in buckets.entries)
        if (e.value.isNotEmpty)
          TaskGroup(
            title: e.key.label,
            bucket: e.key,
            tasks: e.value..sort((a, b) => a.deadline.compareTo(b.deadline)),
          ),
    ];
  }

  // ================= Statistik =================

  int get total => _tasks.length;
  int countByStatus(TaskStatus s) => _tasks.where((t) => t.status == s).length;
  int countByPriority(TaskPriority p) =>
      _tasks.where((t) => t.priority == p).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;
  double get completionRate =>
      total == 0 ? 0 : countByStatus(TaskStatus.selesai) / total;

  List<Task> tasksOfProject(int projectId) =>
      _tasks.where((t) => t.projectId == projectId).toList()
        ..sort(compareTasks);
  List<Task> tasksOfDivision(int divisionId) =>
      _tasks.where((t) => t.divisionId == divisionId).toList()
        ..sort(compareTasks);
  List<Task> tasksOfMember(int memberId) =>
      _tasks.where((t) => t.memberId == memberId).toList()..sort(compareTasks);

  ProjectProgress progressOf(Project project) =>
      ProjectProgress.compute(project, _tasks);

  Task? findById(int id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ================= Setter filter =================

  void setStatusFilter(TaskStatus? value) {
    _statusFilter = value;
    notifyListeners();
  }

  void setProjectFilter(int? value) {
    _projectFilter = value;
    notifyListeners();
  }

  void setDivisionFilter(int? value) {
    _divisionFilter = value;
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? value) {
    _priorityFilter = value;
    notifyListeners();
  }

  void clearFilters() {
    _projectFilter = null;
    _divisionFilter = null;
    _priorityFilter = null;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setGrouping(TaskGrouping value) {
    _grouping = value;
    notifyListeners();
  }

  // ================= CRUD =================

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      _tasks = await _repo.getAll();
      await NotificationService.instance.syncDeadlines(_tasks);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    await _repo.insert(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _repo.update(task);
    await loadTasks();
  }

  Future<void> changeStatus(Task task, TaskStatus status) async {
    if (task.id == null) return;
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) {
      _tasks[i] = _tasks[i].copyWith(status: status);
      notifyListeners();
    }
    await _repo.updateStatus(task.id!, status);
    await NotificationService.instance.syncDeadlines(_tasks);
  }

  /// Dihapus dari list lebih dulu agar Dismissible langsung hilang dari UI.
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _repo.delete(id);
    await NotificationService.instance.syncDeadlines(_tasks);
  }

  Future<int> deleteCompleted() async {
    final count = await _repo.deleteByStatus(TaskStatus.selesai);
    await loadTasks();
    return count;
  }
}
