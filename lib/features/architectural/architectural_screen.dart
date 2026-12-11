import 'package:flutter/material.dart';
import '../../core/quantity_calculator.dart';

class ArchitecturalScreen extends StatefulWidget {
  const ArchitecturalScreen({super.key});

  @override
  State<ArchitecturalScreen> createState() => _ArchitecturalScreenState();
}

class _ArchitecturalScreenState extends State<ArchitecturalScreen> {
  final _lenCtrl = TextEditingController(text: '5000');
  final _widCtrl = TextEditingController(text: '4000');
  final _hgtCtrl = TextEditingController(text: '3000');
  final _doorWCtrl = TextEditingController(text: '900');
  final _openingsM2Ctrl = TextEditingController(text: '4.5');
  final _tileWasteCtrl = TextEditingController(text: '10');

  @override
  Widget build(BuildContext context) {
    final len = double.tryParse(_lenCtrl.text) ?? 0;
    final wid = double.tryParse(_widCtrl.text) ?? 0;
    final hgt = double.tryParse(_hgtCtrl.text) ?? 0;
    final doorW = double.tryParse(_doorWCtrl.text) ?? 0;
    final openMm2 = (double.tryParse(_openingsM2Ctrl.text) ?? 0) * 1e6;
    final waste = double.tryParse(_tileWasteCtrl.text) ?? 10;

    final q = QuantityCalculator.calculateRoom(
      floorAreaMm2: len * wid,
      perimeterMm: 2 * (len + wid),
      wallHeightMm: hgt,
      totalDoorWidthMm: doorW,
      totalOpeningsAreaMm2: openMm2,
      assumptions: QuantityAssumptions(tileWastePercent: waste),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Architectural Room & Quantities')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Editable Room Dimensions (mm)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _lenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Length (mm)'), onChanged: (_) => setState(() {}))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _widCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Width (mm)'), onChanged: (_) => setState(() {}))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _hgtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wall Height (mm)'), onChanged: (_) => setState(() {}))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _doorWCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Door Widths (mm)'), onChanged: (_) => setState(() {}))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _openingsM2Ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Openings Area (m²)'), onChanged: (_) => setState(() {}))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _tileWasteCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tile Waste (%)'), onChanged: (_) => setState(() {}))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Calculated Finish Quantities', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Floor / Ceiling Area: ${q.floorAreaM2.toStringAsFixed(2)} m²'),
                  Text('Perimeter: ${q.perimeterM.toStringAsFixed(2)} m | Skirting: ${q.skirtingLengthM.toStringAsFixed(2)} m'),
                  Text('Net Wall Finish Area: ${q.netWallAreaM2.toStringAsFixed(2)} m² (Gross ${q.grossWallAreaM2.toStringAsFixed(2)} m²)'),
                  Text('Approx. Room Volume: ${q.roomVolumeM3.toStringAsFixed(2)} m³'),
                  const Divider(),
                  Text('600x600 Floor Tiles (incl. ${waste.toStringAsFixed(0)}% waste): ${q.floorTileCountWithWaste} pcs'),
                  Text('Paint Required (2 coats @ 10 m²/L): ${q.paintLitresNeeded.toStringAsFixed(2)} L'),
                  Text('Cement Plaster Volume (15 mm + 10% waste): ${q.plasterVolumeM3.toStringAsFixed(3)} m³'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
