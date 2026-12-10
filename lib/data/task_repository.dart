import '../models/task.dart';
import 'database_helper.dart';

/// Akses data (CRUD) tabel `tasks`.
class TaskRepository {
  TaskRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<List<Task>> getAll() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT t.*,
             p.name AS project_name,  p.color_index AS project_color,
             d.name AS division_name, d.color_index AS division_color,
             m.name AS member_name
      FROM tasks t
      LEFT JOIN projects  p ON t.project_id  = p.id
      LEFT JOIN divisions d ON t.division_id = d.id
      LEFT JOIN members   m ON t.member_id   = m.id
      ORDER BY t.deadline ASC
    ''');
    return rows.map(Task.fromMap).toList();
  }

  Future<int> insert(Task task) async {
    final db = await _helper.database;
    return db.insert('tasks', task.toMap());
  }

  Future<int> update(Task task) async {
    final db = await _helper.database;
    return db.update('tasks', task.toMap(),
        where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> updateStatus(int id, TaskStatus status) async {
    final db = await _helper.database;
    return db.update('tasks', {'status': status.index},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteByStatus(TaskStatus status) async {
    final db = await _helper.database;
    return db.delete('tasks', where: 'status = ?', whereArgs: [status.index]);
  }
}
