import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/app_settings.dart';
import 'data/database_helper.dart';
import 'data/project_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database;

  final settingsController = AppSettingsController();
  await settingsController.load();

  final projectRepository = ProjectRepository(dbHelper);
  await projectRepository.loadProjects();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSettingsController>.value(
          value: settingsController,
        ),
        ChangeNotifierProvider<ProjectRepository>.value(
          value: projectRepository,
        ),
      ],
      child: const ScaleStudioApp(),
    ),
  );
}
