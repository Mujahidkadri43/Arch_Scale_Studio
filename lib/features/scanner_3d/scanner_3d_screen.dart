import 'package:flutter/material.dart';

class Scanner3DScreen extends StatefulWidget {
  const Scanner3DScreen({super.key});

  @override
  State<Scanner3DScreen> createState() => _Scanner3DScreenState();
}

class _Scanner3DScreenState extends State<Scanner3DScreen> {
  int _mode = 0;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Mode A: Photo->3D')),
            ButtonSegment(value: 1, label: Text('Mode B: Photogrammetry')),
            ButtonSegment(value: 2, label: Text('Mode C: Live Scan')),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 14),
        if (_mode == 0)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mode A: Single-Photo AI to 3D', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('Important: Geometry inferred from a single photograph is APPROXIMATE. Hidden surfaces and dimensions are never presented as measured facts.'),
                  SizedBox(height: 8),
                  Text('Requires an optional configured AI-to-3D provider key in Settings and explicit user upload consent.'),
                ],
              ),
            ),
          ),
        if (_mode == 1)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mode B: Multi-Photo Photogrammetry (COLMAP Pipeline)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('Guided Capture Checklist (60-80% overlap, consistent lighting):'),
                  SizedBox(height: 6),
                  Text('- Front, Back, Left, Right rings at eye level'),
                  Text('- 45 deg elevated ring'),
                  Text('- Top / Bottom where accessible'),
                  Text('- Known reference scale bar in scene for metric scaling'),
                  SizedBox(height: 8),
                  Text('Pipeline Stages: Validation -> Feature Extraction -> Matching -> SfM Pose -> Sparse Cloud -> Dense MVS -> Mesh -> Texture -> Cleanup -> Export.'),
                ],
              ),
            ),
          ),
        if (_mode == 2)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mode C: Live Camera 3D Room & Object Scanning', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('iOS: ARKit LiDAR Scene Reconstruction, Apple RoomPlan (iOS 16+), RealityKit Object Capture.'),
                  SizedBox(height: 4),
                  Text('Android: ARCore Depth API + point cloud surface reconstruction on supported devices.'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
