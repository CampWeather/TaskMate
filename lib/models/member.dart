/// Model anggota tim (tabel `members`).
class Member {
  const Member({
    this.id,
    required this.name,
    this.role = '',
    this.divisionId,
    this.divisionName,
    this.divisionColor,
  });

  final int? id;
  final String name;

  /// Peran, mis. "Flutter Developer".
  final String role;
  final int? divisionId;

  // Diisi dari JOIN dengan tabel divisions.
  final String? divisionName;
  final int? divisionColor;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'role': role,
        'division_id': divisionId,
      };

  factory Member.fromMap(Map<String, Object?> map) {
    return Member(
      id: map['id'] as int?,
      name: map['name'] as String,
      role: (map['role'] as String?) ?? '',
      divisionId: map['division_id'] as int?,
      divisionName: map['division_name'] as String?,
      divisionColor: map['division_color'] as int?,
    );
  }
}
