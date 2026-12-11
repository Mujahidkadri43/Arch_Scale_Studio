import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../../data/project_repository.dart';
import '../architectural/architectural_screen.dart';
import '../drawing_measurement/drawing_measurement_screen.dart';
import '../engineering/engineering_screen.dart';
import '../image_measurement/photo_measurement_screen.dart';
import '../live_measurement/live_ar_screen.dart';
import '../material_editor/material_library_screen.dart';
import '../model_viewer/model_viewer_screen.dart';
import '../projects/projects_screen.dart';
import '../scanner_3d/scanner_3d_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  static const _destinations = [
    (label: 'Home', icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard),
    (label: 'Projects', icon: Icons.folder_outlined, activeIcon: Icons.folder),
    (label: 'Measure', icon: Icons.straighten_outlined, activeIcon: Icons.straighten),
    (label: 'Live AR', icon: Icons.view_in_ar_outlined, activeIcon: Icons.view_in_ar),
    (label: '3D Scan', icon: Icons.threed_rotation_outlined, activeIcon: Icons.threed_rotation),
    (label: 'Models', icon: Icons.layers_outlined, activeIcon: Icons.layers),
    (label: 'Settings', icon: Icons.settings_outlined, activeIcon: Icons.settings),
  ];

  void _navigateTo(int index) => setState(() => _selectedIndex = index);

  void _openNewProjectDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => const CreateProjectDialog(),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _HomeTab(
          onNewProject: _openNewProjectDialog,
          onOpenPhotoMeasurement: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PhotoMeasurementScreen()),
          ),
          onOpenDrawingMeasurement: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DrawingMeasurementScreen()),
          ),
          onOpenLiveAr: () => _navigateTo(3),
          onOpenScanner3D: () => _navigateTo(4),
          onOpenArchitectural: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ArchitecturalScreen()),
          ),
          onOpenEngineering: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EngineeringScreen()),
          ),
          onOpenMaterials: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MaterialLibraryScreen()),
          ),
        );
      case 1:
        return const ProjectsScreen();
      case 2:
        return const _MeasurementsHubTab();
      case 3:
        return const LiveArScreen();
      case 4:
        return const Scanner3DScreen();
      case 5:
        return const ModelViewerScreen();
      case 6:
        return const SettingsScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final useRail = width >= 840;
    final settings = context.watch<AppSettingsController>().settings;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.architecture, size: 24),
            const SizedBox(width: 10),
            const Text('ScaleStudio', style: TextStyle(fontWeight: FontWeight.w700)),
            if (settings.advancedMode) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('PRO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Quick Guide',
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showQuickHelp(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _openNewProjectDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Project'),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (useRail)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _navigateTo,
              labelType: NavigationRailLabelType.all,
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.activeIcon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex > 4 ? 0 : _selectedIndex,
              onDestinationSelected: (i) => _navigateTo(i),
              destinations: [
                ..._destinations.take(5).map(
                      (d) => NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.activeIcon),
                        label: d.label,
                      ),
                    ),
              ],
            ),
      drawer: useRail
          ? null
          : Drawer(
              child: ListView(
                children: [
                  const DrawerHeader(
                    decoration: BoxDecoration(color: Color(0xFF0F2942)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('ScaleStudio', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Architectural Measurement & 3D Scan', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  for (int i = 0; i < _destinations.length; i++)
                    ListTile(
                      leading: Icon(_destinations[i].icon),
                      title: Text(_destinations[i].label),
                      selected: _selectedIndex == i,
                      onTap: () {
                        Navigator.pop(context);
                        _navigateTo(i);
                      },
                    ),
                ],
              ),
            ),
    );
  }

  void _showQuickHelp(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ScaleStudio Workflow Guide'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Photo Measurement: Import a photo, calibrate with 2 known points (or 4-point planar perspective), and validate against a second span before measuring.'),
              SizedBox(height: 8),
              Text('2. Drawing Scale: Import PDF/PNG/JPG plans, choose 1:50 / 1:100 / custom scale, and verify with a known gridline.'),
              SizedBox(height: 8),
              Text('3. Live AR & 3D Scan: ScaleStudio auto-detects LiDAR, RoomPlan, and ARCore Depth, and labels every dimension by its measurement source.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it')),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final VoidCallback onNewProject;
  final VoidCallback onOpenPhotoMeasurement;
  final VoidCallback onOpenDrawingMeasurement;
  final VoidCallback onOpenLiveAr;
  final VoidCallback onOpenScanner3D;
  final VoidCallback onOpenArchitectural;
  final VoidCallback onOpenEngineering;
  final VoidCallback onOpenMaterials;

  const _HomeTab({
    required this.onNewProject,
    required this.onOpenPhotoMeasurement,
    required this.onOpenDrawingMeasurement,
    required this.onOpenLiveAr,
    required this.onOpenScanner3D,
    required this.onOpenArchitectural,
    required this.onOpenEngineering,
    required this.onOpenMaterials,
  });

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ProjectRepository>();
    final actions = [
      (title: 'Photo Measurement', subtitle: 'Calibrate & measure photos', icon: Icons.photo_camera_back, onTap: onOpenPhotoMeasurement),
      (title: 'Drawing Scale', subtitle: 'PDF / PNG 1:50, 1:100 plans', icon: Icons.architecture, onTap: onOpenDrawingMeasurement),
      (title: 'Live AR Measure', subtitle: 'ARKit / ARCore / LiDAR', icon: Icons.view_in_ar, onTap: onOpenLiveAr),
      (title: '3D Room & Object Scan', subtitle: 'LiDAR, Photogrammetry, AI', icon: Icons.threed_rotation, onTap: onOpenScanner3D),
      (title: 'Architectural & QS', subtitle: 'Rooms, walls, tiles, paint', icon: Icons.grid_on, onTap: onOpenArchitectural),
      (title: 'Engineering Tools', subtitle: 'Civil, Structural, MEP', icon: Icons.engineering, onTap: onOpenEngineering),
      (title: 'Material Library', subtitle: '16 PBR architectural sets', icon: Icons.palette_outlined, onTap: onOpenMaterials),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 560 ? 3 : 2);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: actions.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                childAspectRatio: 1.45,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, i) {
                final a = actions[i];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: a.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(a.icon, size: 28, color: Theme.of(context).colorScheme.secondary),
                          const SizedBox(height: 8),
                          Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(a.subtitle, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Projects', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            TextButton.icon(onPressed: onNewProject, icon: const Icon(Icons.add), label: const Text('Create')),
          ],
        ),
        if (repo.activeProjects.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No projects yet. Tap "New Project" to create your first architectural or engineering project.'),
            ),
          )
        else
          ...repo.activeProjects.take(5).map(
                (p) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.folder_special_outlined),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${p.projectType} • ${p.location.isEmpty ? "No location set" : p.location}'),
                    trailing: Text(p.projectNumber),
                  ),
                ),
              ),
      ],
    );
  }
}

class _MeasurementsHubTab extends StatelessWidget {
  const _MeasurementsHubTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.photo_size_select_large),
            title: const Text('Photo Measurement & Planar Calibration'),
            subtitle: const Text('2-point reference, multi-reference validation, 4-point homography'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhotoMeasurementScreen())),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.architecture),
            title: const Text('Drawing Scale Measurement (PDF / Image)'),
            subtitle: const Text('1:1 to 1:200 & custom architectural scales, multi-page PDF'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DrawingMeasurementScreen())),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.home_work_outlined),
            title: const Text('Architectural Rooms & Quantity Surveyor'),
            subtitle: const Text('Room areas, openings, tile counts, paint, plaster, concrete'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ArchitecturalScreen())),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.engineering_outlined),
            title: const Text('Civil, Structural & MEP Measurement Tools'),
            subtitle: const Text('Slopes, gradients, beams/columns, pipe & duct route lengths'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EngineeringScreen())),
          ),
        ),
      ],
    );
  }
}
