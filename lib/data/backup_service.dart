import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import 'database_helper.dart';

/// Exports and restores local SQLite project records as portable JSON bundles.
class BackupService {
  final DatabaseHelper _dbHelper;
  BackupService(this._dbHelper);

  Future<File> exportLocalBackup() async {
    final db = await _dbHelper.database;
    final projects = await db.query('projects');
    final spaces = await db.query('spaces');
    final measurements = await db.query('measurements');

    final payload = {
      'schema_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'projects': projects,
      'spaces': spaces,
      'measurements': measurements,
    };

    final dir = await getApplicationDocumentsDirectory();
    final outFile = File(
      '${dir.path}/scalestudio_backup_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await outFile.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
    return outFile;
  }
}
