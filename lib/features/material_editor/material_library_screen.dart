import 'package:flutter/material.dart';
import '../../core/material_catalog.dart';

class MaterialLibraryScreen extends StatefulWidget {
  const MaterialLibraryScreen({super.key});

  @override
  State<MaterialLibraryScreen> createState() => _MaterialLibraryScreenState();
}

class _MaterialLibraryScreenState extends State<MaterialLibraryScreen> {
  late List<ArchitecturalMaterial> _materials;

  @override
  void initState() {
    super.initState();
    _materials = MaterialCatalog.defaultMaterials();
  }

  void _editMaterial(int index) {
    final m = _materials[index];
    double roughness = m.roughness;
    double metallic = m.metallic;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Edit ${m.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Roughness: ${roughness.toStringAsFixed(2)}'),
              Slider(value: roughness, onChanged: (v) => setLocal(() => roughness = v)),
              Text('Metallic: ${metallic.toStringAsFixed(2)}'),
              Slider(value: metallic, onChanged: (v) => setLocal(() => metallic = v)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                setState(() {
                  _materials[index] = m.copyWith(roughness: roughness, metallic: metallic);
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Architectural Material Library')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _materials.length,
        itemBuilder: (_, i) {
          final m = _materials[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: m.baseColor),
              title: Text(m.name),
              subtitle: Text('${m.category} • Roughness ${m.roughness.toStringAsFixed(2)} • Metallic ${m.metallic.toStringAsFixed(2)}'),
              trailing: IconButton(icon: const Icon(Icons.tune), onPressed: () => _editMaterial(i)),
            ),
          );
        },
      ),
    );
  }
}
