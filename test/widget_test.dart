// Pengujian unit untuk model & ViewModel TaskMate PM.
// Jalankan dengan: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/data/task_repository.dart';
import 'package:taskmate/models/project.dart';
import 'package:taskmate/models/project_progress.dart';
import 'package:taskmate/models/task.dart';
import 'package:taskmate/viewmodels/task_viewmodel.dart';

/// Repository palsu (in-memory) agar ViewModel bisa diuji tanpa SQLite.
class FakeTaskRepository extends TaskRepository {
  FakeTaskRepository(this.items);

  final List<Task> items;
  int _nextId = 100;

  @override
  Future<List<Task>> getAll() async => List.of(items);

  @override
  Future<int> insert(Task task) async {
    final id = _nextId++;
    items.add(task.copyWith(id: id));
    return id;
  }

  @override
  Future<int> update(Task task) async {
    final i = items.indexWhere((t) => t.id == task.id);
    if (i != -1) items[i] = task;
    return i == -1 ? 0 : 1;
  }

  @override
  Future<int> updateStatus(int id, TaskStatus status) async {
    final i = items.indexWhere((t) => t.id == id);
    if (i != -1) items[i] = items[i].copyWith(status: status);
    return i == -1 ? 0 : 1;
  }

  @override
  Future<int> delete(int id) async {
    final before = items.length;
    items.removeWhere((t) => t.id == id);
    return before - items.length;
  }

  @override
  Future<int> deleteByStatus(TaskStatus status) async {
    final before = items.length;
    items.removeWhere((t) => t.status == status);
    return before - items.length;
  }
}

Task makeTask(
  int id,
  String title, {
  int projectId = 1,
  int? divisionId,
  String? division,
  String? member,
  TaskStatus status = TaskStatus.belum,
  TaskPriority priority = TaskPriority.sedang,
  Duration offset = const Duration(days: 3),
}) {
  final now = DateTime.now();
  return Task(
    id: id,
    title: title,
    projectId: projectId,
    projectName: 'Proyek $projectId',
    divisionId: divisionId,
    divisionName: division,
    memberName: member,
    startDate: now.subtract(const Duration(days: 1)),
    deadline: now.add(offset),
    priority: priority,
    status: status,
    createdAt: now,
  );
}

void main() {
  group('Model', () {
    test('Task toMap & fromMap menghasilkan data yang sama', () {
      final task = Task(
        id: 1,
        title: 'Endpoint login',
        projectId: 2,
        divisionId: 3,
        memberId: 4,
        startDate: DateTime(2026, 12, 1),
        deadline: DateTime(2026, 12, 5, 17, 0),
        priority: TaskPriority.tinggi,
        status: TaskStatus.proses,
        createdAt: DateTime(2026, 12, 1),
      );
      final copy = Task.fromMap(task.toMap());
      expect(copy.projectId, 2);
      expect(copy.divisionId, 3);
      expect(copy.memberId, 4);
      expect(copy.deadline, task.deadline);
      expect(copy.priority, TaskPriority.tinggi);
      expect(copy.durationDays, 5);
    });

    test('isOverdue benar untuk deadline lewat yang belum selesai', () {
      final overdue = makeTask(1, 'A', offset: const Duration(days: -1));
      final done = makeTask(2, 'B',
          offset: const Duration(days: -1), status: TaskStatus.selesai);
      expect(overdue.isOverdue, isTrue);
      expect(done.isOverdue, isFalse);
    });
  });

  group('ProjectProgress', () {
    final project = Project(
      id: 1,
      name: 'Aplikasi Kasir',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 10),
      createdAt: DateTime(2026, 12, 1),
    );

    Task t(TaskStatus s, DateTime deadline) => Task(
          title: 'x',
          projectId: 1,
          startDate: DateTime(2026, 12, 1),
          deadline: deadline,
          status: s,
          createdAt: DateTime(2026, 12, 1),
        );

    test('On Track bila progres sejalan dengan waktu', () {
      final p = ProjectProgress.compute(
        project,
        [
          t(TaskStatus.selesai, DateTime(2026, 12, 3)),
          t(TaskStatus.belum, DateTime(2026, 12, 9)),
        ],
        now: DateTime(2026, 12, 5),
      );
      expect(p.rate, 0.5);
      expect(p.health, ProjectHealth.onTrack);
    });

    test('Berisiko bila ada tugas terlambat', () {
      final p = ProjectProgress.compute(
        project,
        [t(TaskStatus.belum, DateTime(2026, 12, 3))],
        now: DateTime(2026, 12, 5),
      );
      expect(p.overdue, 1);
      expect(p.health, ProjectHealth.berisiko);
    });

    test('Selesai bila semua tugas selesai', () {
      final p = ProjectProgress.compute(
        project,
        [t(TaskStatus.selesai, DateTime(2026, 12, 3))],
        now: DateTime(2026, 12, 5),
      );
      expect(p.health, ProjectHealth.selesai);
    });
  });

  group('TaskViewModel', () {
    late TaskViewModel vm;

    setUp(() async {
      vm = TaskViewModel(
        repository: FakeTaskRepository([
          makeTask(1, 'Halaman login',
              divisionId: 10, division: 'Frontend', member: 'Andi'),
          makeTask(2, 'API login',
              divisionId: 11,
              division: 'Backend',
              member: 'Budi',
              status: TaskStatus.proses,
              priority: TaskPriority.tinggi),
          makeTask(3, 'Desain dashboard',
              projectId: 2,
              divisionId: 12,
              division: 'UI/UX Design',
              status: TaskStatus.selesai),
        ]),
      );
      await vm.loadTasks();
    });

    test('filter status, proyek, divisi, dan prioritas', () {
      vm.setStatusFilter(TaskStatus.proses);
      expect(vm.filteredTasks.map((t) => t.id), [2]);
      vm.setStatusFilter(null);

      vm.setProjectFilter(2);
      expect(vm.filteredTasks.map((t) => t.id), [3]);
      vm.clearFilters();

      vm.setDivisionFilter(10);
      expect(vm.filteredTasks.single.id, 1);
      vm.clearFilters();

      vm.setPriorityFilter(TaskPriority.tinggi);
      expect(vm.filteredTasks.single.id, 2);
    });

    test('pencarian real-time pada judul, divisi, dan PIC', () {
      vm.setQuery('desain');
      expect(vm.filteredTasks.single.id, 3);
      vm.setQuery('backend');
      expect(vm.filteredTasks.single.id, 2);
      vm.setQuery('andi');
      expect(vm.filteredTasks.single.id, 1);
    });

    test('pengelompokan per divisi dan prioritas', () {
      vm.setGrouping(TaskGrouping.divisi);
      expect(vm.groupedTasks.map((g) => g.title),
          ['Backend', 'Frontend', 'UI/UX Design']);

      vm.setGrouping(TaskGrouping.prioritas);
      expect(vm.groupedTasks.first.title, 'Prioritas Tinggi');
    });

    test('jadwal menyembunyikan tugas selesai', () {
      final groups = vm.scheduleGroups();
      final ids = groups.expand((g) => g.tasks).map((t) => t.id);
      expect(ids, isNot(contains(3)));
    });

    test('tambah, ubah status, dan hapus tugas', () async {
      await vm.addTask(makeTask(0, 'Testing login'));
      expect(vm.total, 4);

      await vm.changeStatus(vm.findById(1)!, TaskStatus.selesai);
      expect(vm.findById(1)!.status, TaskStatus.selesai);

      await vm.deleteTask(1);
      expect(vm.findById(1), isNull);
    });
  });
}
