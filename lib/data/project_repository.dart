import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/measurement_models.dart';
import 'database_helper.dart';

class ProjectRepository extends ChangeNotifier {
  final DatabaseHelper _dbHelper;
  final Uuid _uuid = const Uuid();

  List<ProjectModel> _projects = [];
  List<MeasurementRecord> _recentMeasurements = [];

  ProjectRepository(this._dbHelper);

  List<ProjectModel> get projects => List.unmodifiable(_projects);
  List<ProjectModel> get activeProjects =>
      _projects.where((p) => !p.isArchived).toList();
  List<MeasurementRecord> get recentMeasurements =>
      List.unmodifiable(_recentMeasurements);

  Future<void> loadProjects() async {
    final db = await _dbHelper.database;
    final rows = await db.query('projects', orderBy: 'updated_at DESC');
    _projects = rows.map(ProjectModel.fromMap).toList();

    final mRows = await db.query(
      'measurements',
      orderBy: 'created_at DESC',
      limit: 50,
    );
    _recentMeasurements = mRows.map(MeasurementRecord.fromMap).toList();
    notifyListeners();
  }

  Future<ProjectModel> createProject({
    required String name,
    String clientName = '',
    String location = '',
    String projectNumber = '',
    String description = '',
    String projectType = 'Architectural',
    String notes = '',
  }) async {
    final now = DateTime.now();
    final project = ProjectModel(
      id: _uuid.v4(),
      name: name.trim(),
      clientName: clientName.trim(),
      location: location.trim(),
      projectNumber: projectNumber.trim(),
      description: description.trim(),
      projectType: projectType,
      notes: notes.trim(),
      createdAt: now,
      updatedAt: now,
    );
    final db = await _dbHelper.database;
    await db.insert('projects', project.toMap());
    _projects.insert(0, project);
    notifyListeners();
    return project;
  }

  Future<void> updateProject(ProjectModel project) async {
    final updated = project.copyWith(updatedAt: DateTime.now());
    final db = await _dbHelper.database;
    await db.update(
      'projects',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    final idx = _projects.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _projects[idx] = updated;
      notifyListeners();
    }
  }

  Future<ProjectModel> duplicateProject(ProjectModel source) async {
    return createProject(
      name: '${source.name} (Copy)',
      clientName: source.clientName,
      location: source.location,
      projectNumber: source.projectNumber,
      description: source.description,
      projectType: source.projectType,
      notes: source.notes,
    );
  }

  Future<void> deleteProject(String id) async {
    final db = await _dbHelper.database;
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
    _projects.removeWhere((p) => p.id == id);
    _recentMeasurements.removeWhere((m) => m.projectId == id);
    notifyListeners();
  }

  Future<void> saveMeasurement(MeasurementRecord record) async {
    final db = await _dbHelper.database;
    await db.insert('measurements', record.toMap());
    _recentMeasurements.insert(0, record);
    notifyListeners();
  }

  Future<List<MeasurementRecord>> getMeasurementsForProject(String projectId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'measurements',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'created_at DESC',
    );
    return rows.map(MeasurementRecord.fromMap).toList();
  }
}
