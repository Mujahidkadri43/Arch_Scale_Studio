import 'package:flutter/material.dart';
import '../../core/geometry_engine.dart';
import '../../core/quantity_calculator.dart';

class EngineeringScreen extends StatefulWidget {
  const EngineeringScreen({super.key});

  @override
  State<EngineeringScreen> createState() => _EngineeringScreenState();
}

class _EngineeringScreenState extends State<EngineeringScreen> {
  final _riseCtrl = TextEditingController(text: '250');
  final _runCtrl = TextEditingController(text: '10000');
  final _beamLenCtrl = TextEditingController(text: '6000');
  final _beamWidCtrl = TextEditingController(text: '300');
  final _beamDepCtrl = TextEditingController(text: '600');

  @override
  Widget build(BuildContext context) {
    final rise = double.tryParse(_riseCtrl.text) ?? 0;
    final run = double.tryParse(_runCtrl.text) ?? 1;
    final slopePct = GeometryEngine.slopePercentage(rise, run);
    final grad = GeometryEngine.gradientRatio(rise, run);

    final concrete = QuantityCalculator.concreteVolumeM3(
      lengthMm: double.tryParse(_beamLenCtrl.text) ?? 0,
      widthMm: double.tryParse(_beamWidCtrl.text) ?? 0,
      depthMm: double.tryParse(_beamDepCtrl.text) ?? 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Civil, Structural & MEP Tools')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.amber.shade50,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Notice: Engineering tools provide geometric measurement and documentation support only. '
                'They are not certified structural, hydraulic, or electrical design calculations.',
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Civil — Slope & Gradient Calculator', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _riseCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Elevation Diff / Rise (mm)'), onChanged: (_) => setState(() {}))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _runCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Horizontal Run (mm)'), onChanged: (_) => setState(() {}))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Slope: ${slopePct.toStringAsFixed(2)}% | Gradient: $grad', style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Structural — Element Concrete Volume (5% waste)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _beamLenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Length (mm)'), onChanged: (_) => setState(() {}))),
                      const SizedBox(width: 6),
                      Expanded(child: TextField(controller: _beamWidCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Width (mm)'), onChanged: (_) => setState(() {}))),
                      const SizedBox(width: 6),
                      Expanded(child: TextField(controller: _beamDepCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Depth (mm)'), onChanged: (_) => setState(() {}))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Estimated Concrete Volume: ${concrete.toStringAsFixed(3)} m³', style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
