/// Prioritas tugas. Index enum disimpan ke database (0, 1, 2).
enum TaskPriority {
  rendah('Rendah'),
  sedang('Sedang'),
  tinggi('Tinggi');

  const TaskPriority(this.label);
  final String label;
}

/// Status pengerjaan tugas. Index enum disimpan ke database (0, 1, 2).
enum TaskStatus {
  belum('Belum'),
  proses('Proses'),
  selesai('Selesai');

  const TaskStatus(this.label);
  final String label;
}

/// Model tugas tim (tabel `tasks`).
class Task {
  const Task({
    this.id,
    required this.title,
    this.description = '',
    required this.projectId,
    this.divisionId,
    this.memberId,
    required this.startDate,
    required this.deadline,
    this.priority = TaskPriority.sedang,
    this.status = TaskStatus.belum,
    required this.createdAt,
    this.projectName,
    this.projectColor,
    this.divisionName,
    this.divisionColor,
    this.memberName,
  });

  final int? id;
  final String title;
  final String description;
  final int projectId;
  final int? divisionId;

  /// PIC (anggota yang bertanggung jawab).
  final int? memberId;
  final DateTime startDate;
  final DateTime deadline;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;

  // Diisi dari JOIN (tidak disimpan di tabel tasks).
  final String? projectName;
  final int? projectColor;
  final String? divisionName;
  final int? divisionColor;
  final String? memberName;

  bool get isDone => status == TaskStatus.selesai;

  /// Terlambat = belum selesai dan deadline sudah lewat.
  bool get isOverdue => !isDone && deadline.isBefore(DateTime.now());

  /// Lama pengerjaan terjadwal (hari, termasuk hari mulai).
  int get durationDays {
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final e = DateTime(deadline.year, deadline.month, deadline.day);
    return e.difference(s).inDays + 1;
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'project_id': projectId,
        'division_id': divisionId,
        'member_id': memberId,
        'start_date': startDate.millisecondsSinceEpoch,
        'deadline': deadline.millisecondsSinceEpoch,
        'priority': priority.index,
        'status': status.index,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Task.fromMap(Map<String, Object?> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      projectId: map['project_id'] as int,
      divisionId: map['division_id'] as int?,
      memberId: map['member_id'] as int?,
      startDate: DateTime.fromMillisecondsSinceEpoch(map['start_date'] as int),
      deadline: DateTime.fromMillisecondsSinceEpoch(map['deadline'] as int),
      priority: TaskPriority.values[map['priority'] as int],
      status: TaskStatus.values[map['status'] as int],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      projectName: map['project_name'] as String?,
      projectColor: map['project_color'] as int?,
      divisionName: map['division_name'] as String?,
      divisionColor: map['division_color'] as int?,
      memberName: map['member_name'] as String?,
    );
  }

  Task copyWith({int? id, TaskStatus? status}) {
    return Task(
      id: id ?? this.id,
      title: title,
      description: description,
      projectId: projectId,
      divisionId: divisionId,
      memberId: memberId,
      startDate: startDate,
      deadline: deadline,
      priority: priority,
      status: status ?? this.status,
      createdAt: createdAt,
      projectName: projectName,
      projectColor: projectColor,
      divisionName: divisionName,
      divisionColor: divisionColor,
      memberName: memberName,
    );
  }
}
