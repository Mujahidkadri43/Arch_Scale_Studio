import 'package:flutter/material.dart';

class ModelViewerScreen extends StatefulWidget {
  const ModelViewerScreen({super.key});

  @override
  State<ModelViewerScreen> createState() => _ModelViewerScreenState();
}

class _ModelViewerScreenState extends State<ModelViewerScreen> {
  String _cameraPreset = 'Perspective';
  String _renderMode = 'Textured';

  static const _views = ['Perspective', 'Orthographic', 'Front', 'Back', 'Top', 'Bottom', 'Left', 'Right'];
  static const _modes = ['Textured', 'Solid', 'Wireframe'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ..._views.map((v) => ChoiceChip(
                    label: Text(v),
                    selected: _cameraPreset == v,
                    onSelected: (_) => setState(() => _cameraPreset = v),
                  )),
              ..._modes.map((m) => FilterChip(
                    label: Text(m),
                    selected: _renderMode == m,
                    onSelected: (_) => setState(() => _renderMode = m),
                  )),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.blueGrey.shade700),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.view_in_ar, size: 56, color: Colors.lightBlueAccent),
                  const SizedBox(height: 12),
                  Text(
                    '3D Viewport — $_cameraPreset | $_renderMode',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Import or scan a GLB, glTF, OBJ, USDZ, or STL model to inspect X/Y/Z bounds, surface area, and closed-mesh volume.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
