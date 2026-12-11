import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  DatabaseHelper._();

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'scalestudio_v1.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE projects (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        client_name TEXT,
        location TEXT,
        project_number TEXT,
        description TEXT,
        project_type TEXT,
        notes TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE spaces (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        building_name TEXT NOT NULL,
        floor_name TEXT NOT NULL,
        room_name TEXT NOT NULL,
        length_mm REAL,
        width_mm REAL,
        height_mm REAL,
        area_mm2 REAL,
        perimeter_mm REAL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE measurements (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        space_label TEXT,
        label TEXT NOT NULL,
        tool_type TEXT NOT NULL,
        provenance TEXT NOT NULL,
        value_canonical REAL NOT NULL,
        uncertainty_percent REAL,
        points_json TEXT,
        color_argb INTEGER NOT NULL DEFAULT 4278220726,
        visible INTEGER NOT NULL DEFAULT 1,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE media_assets (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        asset_type TEXT NOT NULL, -- photo, drawing, model_3d
        original_path TEXT NOT NULL,
        annotated_path TEXT,
        calibration_json TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');
  }
}
