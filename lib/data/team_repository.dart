import '../models/division.dart';
import '../models/member.dart';
import 'database_helper.dart';

/// Akses data (CRUD) tabel `divisions` dan `members`.
class TeamRepository {
  TeamRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  // ---------------- Divisi ----------------
  Future<List<Division>> getDivisions() async {
    final db = await _helper.database;
    final rows =
        await db.query('divisions', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(Division.fromMap).toList();
  }

  Future<int> insertDivision(Division division) async {
    final db = await _helper.database;
    return db.insert('divisions', division.toMap());
  }

  Future<int> updateDivision(Division division) async {
    final db = await _helper.database;
    return db.update('divisions', division.toMap(),
        where: 'id = ?', whereArgs: [division.id]);
  }

  /// Anggota & tugas di divisi ini tetap ada, hanya divisinya dikosongkan.
  Future<int> deleteDivision(int id) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      await txn.update('tasks', {'division_id': null},
          where: 'division_id = ?', whereArgs: [id]);
      await txn.update('members', {'division_id': null},
          where: 'division_id = ?', whereArgs: [id]);
      return txn.delete('divisions', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ---------------- Anggota ----------------
  Future<List<Member>> getMembers() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT m.*, d.name AS division_name, d.color_index AS division_color
      FROM members m
      LEFT JOIN divisions d ON m.division_id = d.id
      ORDER BY m.name COLLATE NOCASE ASC
    ''');
    return rows.map(Member.fromMap).toList();
  }

  Future<int> insertMember(Member member) async {
    final db = await _helper.database;
    return db.insert('members', member.toMap());
  }

  Future<int> updateMember(Member member) async {
    final db = await _helper.database;
    return db.update('members', member.toMap(),
        where: 'id = ?', whereArgs: [member.id]);
  }

  /// Tugas milik anggota ini tetap ada, PIC-nya dikosongkan.
  Future<int> deleteMember(int id) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      await txn.update('tasks', {'member_id': null},
          where: 'member_id = ?', whereArgs: [id]);
      return txn.delete('members', where: 'id = ?', whereArgs: [id]);
    });
  }
}
