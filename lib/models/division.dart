/// Model divisi tim (tabel `divisions`), mis. Frontend, Backend, Design.
class Division {
  const Division({this.id, required this.name, this.colorIndex = 0});

  final int? id;
  final String name;
  final int colorIndex;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'color_index': colorIndex,
      };

  factory Division.fromMap(Map<String, Object?> map) {
    return Division(
      id: map['id'] as int?,
      name: map['name'] as String,
      colorIndex: (map['color_index'] as int?) ?? 0,
    );
  }
}
