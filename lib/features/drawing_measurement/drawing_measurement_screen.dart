import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../../core/calibration_engine.dart';
import '../../core/unit_converter.dart';

class DrawingMeasurementScreen extends StatefulWidget {
  const DrawingMeasurementScreen({super.key});

  @override
  State<DrawingMeasurementScreen> createState() => _DrawingMeasurementScreenState();
}

class _DrawingMeasurementScreenState extends State<DrawingMeasurementScreen> {
  String? _fileName;
  double _selectedScale = 50.0; // 1:50 default
  double _dpi = 150.0;
  final _customScaleCtrl = TextEditingController();
  final _paperSpanMmCtrl = TextEditingController(text: '20');
  CalibrationModel? _calibration;

  static const _presetScales = [1.0, 5.0, 10.0, 20.0, 25.0, 50.0, 75.0, 100.0, 150.0, 200.0];

  @override
  void initState() {
    super.initState();
    _recomputeCalibration();
  }

  void _recomputeCalibration() {
    final pixelsPerPaperMm = _dpi / 25.4;
    _calibration = CalibrationModel.fromDrawingScale(
      scaleDenominator: _selectedScale,
      pixelsPerPaperMm: pixelsPerPaperMm,
    );
  }

  Future<void> _importDrawing() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'dxf', 'ifc'],
    );
    if (result == null || result.files.isEmpty) return;
    setState(() => _fileName = result.files.single.name);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsController>().settings;
    final paperMm = double.tryParse(_paperSpanMmCtrl.text) ?? 20.0;
    final actualMm = paperMm * _selectedScale;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drawing Scale Measurement'),
        actions: [
          IconButton(
            tooltip: 'Import PDF / Image / DXF',
            icon: const Icon(Icons.upload_file),
            onPressed: _importDrawing,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(_fileName ?? 'No drawing imported'),
              subtitle: const Text('Supports PDF, PNG, JPG, JPEG. DXF/IFC via parser; DWG via licensed conversion service.'),
              trailing: FilledButton(onPressed: _importDrawing, child: const Text('Import')),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Architectural Drawing Scale', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presetScales.map((s) {
                      return ChoiceChip(
                        label: Text('1:${s.toInt()}'),
                        selected: _selectedScale == s,
                        onSelected: (_) => setState(() {
                          _selectedScale = s;
                          _recomputeCalibration();
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _customScaleCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Custom Scale Denominator (1:N)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          final v = double.tryParse(_customScaleCtrl.text);
                          if (v != null && v > 0) {
                            setState(() {
                              _selectedScale = v;
                              _recomputeCalibration();
                            });
                          }
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _paperSpanMmCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Verify Paper Span (mm on sheet)'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'At 1:${_selectedScale.toStringAsFixed(0)}, ${paperMm.toStringAsFixed(1)} mm on drawing = '
                    '${UnitConverter.formatLength(actualMm, settings.lengthUnit, precision: settings.decimalPrecision)} actual size.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Active calibration factor: ${_calibration?.mmPerPixel?.toStringAsFixed(4)} real mm/px @ ${_dpi.toInt()} DPI',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
