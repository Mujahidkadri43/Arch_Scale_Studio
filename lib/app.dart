import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_settings.dart';
import 'core/theme.dart';
import 'features/dashboard/dashboard_screen.dart';

class ScaleStudioApp extends StatelessWidget {
  const ScaleStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsController>().settings;

    return MaterialApp(
      title: 'ScaleStudio',
      debugShowCheckedModeBanner: false,
      theme: ScaleStudioTheme.lightTheme,
      darkTheme: ScaleStudioTheme.darkTheme,
      themeMode: settings.themeMode,
      home: const DashboardScreen(),
    );
  }
}
