import '../models/project.dart';
import 'database_helper.dart';

/// Akses data (CRUD) tabel `projects`.
class ProjectRepository {
  ProjectRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<List<Project>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query('projects', orderBy: 'end_date ASC');
    return rows.map(Project.fromMap).toList();
  }

  Future<int> insert(Project project) async {
    final db = await _helper.database;
    return db.insert('projects', project.toMap());
  }

  Future<int> update(Project project) async {
    final db = await _helper.database;
    return db.update('projects', project.toMap(),
        where: 'id = ?', whereArgs: [project.id]);
  }

  /// Menghapus proyek beserta seluruh tugasnya.
  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      await txn.delete('tasks', where: 'project_id = ?', whereArgs: [id]);
      return txn.delete('projects', where: 'id = ?', whereArgs: [id]);
    });
  }
}
