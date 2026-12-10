import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Singleton pengelola koneksi database SQLite.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'taskmate_pm.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      join(dir, _dbName),
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE projects (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        description TEXT,
        start_date  INTEGER NOT NULL,
        end_date    INTEGER NOT NULL,
        color_index INTEGER NOT NULL DEFAULT 0,
        created_at  INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE divisions (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        color_index INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE members (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        role        TEXT,
        division_id INTEGER,
        FOREIGN KEY (division_id) REFERENCES divisions (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        title       TEXT    NOT NULL,
        description TEXT,
        project_id  INTEGER NOT NULL,
        division_id INTEGER,
        member_id   INTEGER,
        start_date  INTEGER NOT NULL,
        deadline    INTEGER NOT NULL,
        priority    INTEGER NOT NULL DEFAULT 1,
        status      INTEGER NOT NULL DEFAULT 0,
        created_at  INTEGER NOT NULL,
        FOREIGN KEY (project_id)  REFERENCES projects (id)  ON DELETE CASCADE,
        FOREIGN KEY (division_id) REFERENCES divisions (id) ON DELETE SET NULL,
        FOREIGN KEY (member_id)   REFERENCES members (id)   ON DELETE SET NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_tasks_project ON tasks (project_id)');

    // Divisi awal agar aplikasi langsung bisa dipakai.
    final batch = db.batch();
    batch.insert('divisions', {'name': 'Frontend', 'color_index': 2});
    batch.insert('divisions', {'name': 'Backend', 'color_index': 1});
    batch.insert('divisions', {'name': 'UI/UX Design', 'color_index': 4});
    batch.insert('divisions', {'name': 'Quality Assurance', 'color_index': 3});
    await batch.commit(noResult: true);
  }
}
