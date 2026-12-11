import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/measurement_models.dart';
import '../../data/project_repository.dart';
import '../exporting/export_service.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ProjectRepository>();
    final projects = repo.projects;

    return Scaffold(
      body: projects.isEmpty
          ? const Center(child: Text('No projects created yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, i) {
                final p = projects[i];
                return Card(
                  child: ListTile(
                    leading: Icon(p.isArchived ? Icons.archive_outlined : Icons.folder_outlined),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${p.projectType} | Client: ${p.clientName.isEmpty ? "—" : p.clientName} | ${p.location}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'duplicate') {
                          await repo.duplicateProject(p);
                        } else if (action == 'archive') {
                          await repo.updateProject(p.copyWith(isArchived: !p.isArchived));
                        } else if (action == 'export_pdf') {
                          final measurements = await repo.getMeasurementsForProject(p.id);
                          final file = await ExportService.exportProjectPdfReport(
                            project: p,
                            measurements: measurements,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('PDF Report exported: ${file.path}')),
                            );
                          }
                        } else if (action == 'delete') {
                          await repo.deleteProject(p.id);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                        PopupMenuItem(
                          value: 'archive',
                          child: Text(p.isArchived ? 'Unarchive' : 'Archive'),
                        ),
                        const PopupMenuItem(value: 'export_pdf', child: Text('Export PDF Report')),
                        const PopupMenuItem(value: 'delete', child: Text('Delete Project')),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const CreateProjectDialog(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Project'),
      ),
    );
  }
}

class CreateProjectDialog extends StatefulWidget {
  const CreateProjectDialog({super.key});

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _clientCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _projectType = 'Architectural';

  static const _types = ['Architectural', 'Civil', 'Structural', 'MEP', 'Interior Design', 'Survey'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _clientCtrl.dispose();
    _locationCtrl.dispose();
    _numberCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Project'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Project Name *'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(controller: _clientCtrl, decoration: const InputDecoration(labelText: 'Client Name')),
              const SizedBox(height: 10),
              TextFormField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
              const SizedBox(height: 10),
              TextFormField(controller: _numberCtrl, decoration: const InputDecoration(labelText: 'Project Number')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _projectType,
                decoration: const InputDecoration(labelText: 'Project Type'),
                items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _projectType = v ?? 'Architectural'),
              ),
              const SizedBox(height: 10),
              TextFormField(controller: _descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description / Notes')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            await context.read<ProjectRepository>().createProject(
                  name: _nameCtrl.text,
                  clientName: _clientCtrl.text,
                  location: _locationCtrl.text,
                  projectNumber: _numberCtrl.text,
                  description: _descCtrl.text,
                  projectType: _projectType,
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Save Project'),
        ),
      ],
    );
  }
}
