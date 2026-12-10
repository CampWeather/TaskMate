/// Model proyek (tabel `projects`).
class Project {
  const Project({
    this.id,
    required this.name,
    this.description = '',
    required this.startDate,
    required this.endDate,
    this.colorIndex = 0,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final int colorIndex;
  final DateTime createdAt;

  /// Akhir hari deadline proyek (23:59:59).
  DateTime get endOfLastDay =>
      DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'description': description,
        'start_date': startDate.millisecondsSinceEpoch,
        'end_date': endDate.millisecondsSinceEpoch,
        'color_index': colorIndex,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Project.fromMap(Map<String, Object?> map) {
    return Project(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      startDate: DateTime.fromMillisecondsSinceEpoch(map['start_date'] as int),
      endDate: DateTime.fromMillisecondsSinceEpoch(map['end_date'] as int),
      colorIndex: (map['color_index'] as int?) ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
