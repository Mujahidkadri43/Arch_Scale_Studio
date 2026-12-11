import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_settings.dart';
import '../../core/calibration_engine.dart';
import '../../core/geometry_engine.dart';
import '../../core/measurement_models.dart';
import '../../core/unit_converter.dart';

class PhotoMeasurementScreen extends StatefulWidget {
  const PhotoMeasurementScreen({super.key});

  @override
  State<PhotoMeasurementScreen> createState() => _PhotoMeasurementScreenState();
}

class _PhotoMeasurementScreenState extends State<PhotoMeasurementScreen> {
  File? _imageFile;
  CalibrationModel? _calibration;
  CalibrationValidationResult? _validation;
  MeasurementToolType _activeTool = MeasurementToolType.pointToPoint;
  bool _isCalibrating = false;
  bool _isPlanarQuadMode = false;
  final List<Point2D> _draftPoints = [];
  final List<MeasurementRecord> _measurements = [];
  final List<MeasurementRecord> _redoStack = [];
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return;
    setState(() {
      _imageFile = File(picked.path);
      _calibration = null;
      _validation = null;
      _draftPoints.clear();
      _measurements.clear();
      _redoStack.clear();
    });
  }

  void _handleCanvasTap(Offset localPos) {
    final candidate = Point2D(localPos.dx, localPos.dy);
    final settings = context.read<AppSettingsController>().settings;
    final allExisting = _measurements.expand((m) => m.pointsPx).toList();
    final pt = settings.snapEnabled
        ? GeometryEngine.snapToPoint(candidate, allExisting)
        : candidate;

    setState(() => _draftPoints.add(pt));

    if (_isCalibrating) {
      if (!_isPlanarQuadMode && _draftPoints.length == 2) {
        _promptTwoPointCalibration(_draftPoints[0], _draftPoints[1]);
      } else if (_isPlanarQuadMode && _draftPoints.length == 4) {
        _promptPlanarQuadCalibration(List.of(_draftPoints));
      }
      return;
    }

    if (_calibration == null || !_calibration!.isCalibrated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo is uncalibrated. Run Reference Scale Calibration before measuring.'),
        ),
      );
      setState(() => _draftPoints.clear());
      return;
    }

    if (_activeTool == MeasurementToolType.pointToPoint ||
        _activeTool == MeasurementToolType.horizontal ||
        _activeTool == MeasurementToolType.vertical ||
        _activeTool == MeasurementToolType.diagonal ||
        _activeTool == MeasurementToolType.wallThickness ||
        _activeTool == MeasurementToolType.height) {
      if (_draftPoints.length == 2) {
        _commitTwoPointMeasurement(_draftPoints[0], _draftPoints[1]);
      }
    } else if (_activeTool == MeasurementToolType.angle && _draftPoints.length == 3) {
      final wA = _calibration!.toWorldMm(_draftPoints[0]);
      final wB = _calibration!.toWorldMm(_draftPoints[1]);
      final wC = _calibration!.toWorldMm(_draftPoints[2]);
      final angleRad = GeometryEngine.angleAtVertexRadians(wA, wB, wC);
      _addRecord(
        label: 'Angle ${_measurements.length + 1}',
        valueCanonical: angleRad,
        points: List.of(_draftPoints),
      );
    }
  }

  void _commitTwoPointMeasurement(Point2D a, Point2D b) {
    final wA = _calibration!.toWorldMm(a);
    final wB = _calibration!.toWorldMm(b);
    double valMm;
    if (_activeTool == MeasurementToolType.horizontal) {
      valMm = GeometryEngine.horizontalDistance2D(wA, wB);
    } else if (_activeTool == MeasurementToolType.vertical ||
        _activeTool == MeasurementToolType.height) {
      valMm = GeometryEngine.verticalDistance2D(wA, wB);
    } else {
      valMm = GeometryEngine.distance2D(wA, wB);
    }
    _addRecord(
      label: '${_activeTool.name} ${_measurements.length + 1}',
      valueCanonical: valMm,
      points: [a, b],
    );
  }

  void _completeMultiPointTool() {
    if (_calibration == null || _draftPoints.length < 3) return;
    final worldPts = _draftPoints.map(_calibration!.toWorldMm).toList();
    double value;
    if (_activeTool == MeasurementToolType.polygonArea ||
        _activeTool == MeasurementToolType.rectangleArea) {
      value = GeometryEngine.polygonArea(worldPts);
    } else if (_activeTool == MeasurementToolType.perimeter) {
      value = GeometryEngine.polygonPerimeter(worldPts);
    } else {
      value = GeometryEngine.polylineLength(worldPts);
    }
    _addRecord(
      label: '${_activeTool.name} ${_measurements.length + 1}',
      valueCanonical: value,
      points: List.of(_draftPoints),
    );
  }

  void _addRecord({
    required String label,
    required double valueCanonical,
    required List<Point2D> points,
  }) {
    setState(() {
      _measurements.add(
        MeasurementRecord(
          id: _uuid.v4(),
          projectId: 'active_session',
          label: label,
          toolType: _activeTool,
          provenance: MeasurementProvenance.measuredCalibrated,
          valueCanonical: valueCanonical,
          uncertaintyPercent: _validation?.estimatedUncertaintyPercent,
          pointsPx: points,
          createdAt: DateTime.now(),
        ),
      );
      _redoStack.clear();
      _draftPoints.clear();
    });
  }

  Future<void> _promptTwoPointCalibration(Point2D p1, Point2D p2) async {
    final ctrl = TextEditingController(text: '1200');
    LengthUnit unit = context.read<AppSettingsController>().settings.lengthUnit;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reference Scale Calibration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the actual real-world distance between the two selected points:'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Actual Reference Dimension'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<LengthUnit>(
              value: unit,
              items: LengthUnit.values
                  .map((u) => DropdownMenuItem(value: u, child: Text(u.name)))
                  .toList(),
              onChanged: (u) => unit = u ?? LengthUnit.mm,
              decoration: const InputDecoration(labelText: 'Unit'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apply Calibration')),
        ],
      ),
    );

    if (confirmed == true) {
      final val = double.tryParse(ctrl.text);
      if (val != null && val > 0) {
        final mm = UnitConverter.lengthToMm(val, unit);
        try {
          final model = CalibrationModel.fromTwoPoints(p1: p1, p2: p2, actualDistanceMm: mm);
          setState(() {
            _calibration = model;
            _isCalibrating = false;
            _draftPoints.clear();
          });
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      }
    } else {
      setState(() => _draftPoints.clear());
    }
  }

  Future<void> _promptPlanarQuadCalibration(List<Point2D> quad) async {
    final wCtrl = TextEditingController(text: '2400');
    final hCtrl = TextEditingController(text: '1200');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('4-Point Planar Perspective Calibration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the real-world width & height (mm) of the 4-corner planar rectangle:'),
            const SizedBox(height: 10),
            TextField(controller: wCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Real Width (mm)')),
            const SizedBox(height: 10),
            TextField(controller: hCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Real Height (mm)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Compute Homography')),
        ],
      ),
    );
    if (ok == true) {
      final rw = double.tryParse(wCtrl.text) ?? 0;
      final rh = double.tryParse(hCtrl.text) ?? 0;
      if (rw > 0 && rh > 0) {
        try {
          final model = CalibrationModel.fromPlanarQuad(
            imageQuadPx: quad,
            realWidthMm: rw,
            realHeightMm: rh,
          );
          setState(() {
            _calibration = model;
            _isCalibrating = false;
            _isPlanarQuadMode = false;
            _draftPoints.clear();
          });
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      }
    } else {
      setState(() => _draftPoints.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsController>().settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Measurement'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            icon: const Icon(Icons.undo),
            onPressed: _measurements.isEmpty
                ? null
                : () => setState(() => _redoStack.add(_measurements.removeLast())),
          ),
          IconButton(
            tooltip: 'Redo',
            icon: const Icon(Icons.redo),
            onPressed: _redoStack.isEmpty
                ? null
                : () => setState(() => _measurements.add(_redoStack.removeLast())),
          ),
          IconButton(
            tooltip: 'Gallery',
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: () => _pickImage(ImageSource.gallery),
          ),
          IconButton(
            tooltip: 'Camera',
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: () => _pickImage(ImageSource.camera),
          ),
        ],
      ),
      body: Column(
        children: [
          // Calibration status banner
          Container(
            width: double.infinity,
            color: _calibration?.isCalibrated == true ? Colors.green.shade800 : Colors.amber.shade900,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Icon(
                  _calibration?.isCalibrated == true ? Icons.verified : Icons.warning_amber,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _calibration?.isCalibrated == true
                        ? 'Calibrated (${_calibration!.method.name}) • Plane-locked'
                        : 'Uncalibrated — Select 2-Point or 4-Point Planar Calibration first',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isCalibrating = true;
                    _isPlanarQuadMode = false;
                    _draftPoints.clear();
                  }),
                  child: const Text('2-Pt Calibrate', style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isCalibrating = true;
                    _isPlanarQuadMode = true;
                    _draftPoints.clear();
                  }),
                  child: const Text('4-Pt Planar', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          // Tool strip
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              children: MeasurementToolType.values.map((tool) {
                final selected = _activeTool == tool && !_isCalibrating;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(tool.name),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      _isCalibrating = false;
                      _activeTool = tool;
                      _draftPoints.clear();
                    }),
                  ),
                );
              }).toList(),
            ),
          ),
          // Interactive image canvas
          Expanded(
            child: GestureDetector(
              onTapDown: (d) => _handleCanvasTap(d.localPosition),
              child: Container(
                width: double.infinity,
                color: Colors.black87,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_imageFile != null)
                      Image.file(_imageFile!, fit: BoxFit.contain)
                    else
                      const Center(
                        child: Text(
                          'Import a photo from Camera or Gallery to begin calibrated measurement.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    CustomPaint(
                      painter: _MeasurementOverlayPainter(
                        measurements: _measurements,
                        draftPoints: _draftPoints,
                        settings: settings,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_draftPoints.length >= 3 && !_isCalibrating)
            Padding(
              padding: const EdgeInsets.all(8),
              child: FilledButton.icon(
                onPressed: _completeMultiPointTool,
                icon: const Icon(Icons.check),
                label: Text('Complete ${_activeTool.name} (${_draftPoints.length} points)'),
              ),
            ),
          // Measurement results strip
          SizedBox(
            height: 110,
            child: _measurements.isEmpty
                ? const Center(child: Text('Measurements will appear here once calibrated.'))
                : ListView.builder(
                    itemCount: _measurements.length,
                    itemBuilder: (_, i) {
                      final m = _measurements[i];
                      final display = m.isAngle
                          ? UnitConverter.formatAngle(m.valueCanonical, settings.angleUnit)
                          : m.isArea
                              ? UnitConverter.formatArea(m.valueCanonical, settings.areaUnit, precision: settings.decimalPrecision)
                              : settings.showDualUnits
                                  ? UnitConverter.formatDualLength(m.valueCanonical, metricUnit: settings.lengthUnit)
                                  : UnitConverter.formatLength(m.valueCanonical, settings.lengthUnit, precision: settings.decimalPrecision);
                      return ListTile(
                        dense: true,
                        title: Text('${m.label}: $display'),
                        subtitle: Text('Source: ${m.provenance.name}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => setState(() => _measurements.removeAt(i)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementOverlayPainter extends CustomPainter {
  final List<MeasurementRecord> measurements;
  final List<Point2D> draftPoints;
  final AppSettings settings;

  _MeasurementOverlayPainter({
    required this.measurements,
    required this.draftPoints,
    required this.settings,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = settings.defaultAnnotationColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final draftPaint = Paint()
      ..color = Colors.amberAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()..color = Colors.white;

    for (final m in measurements) {
      if (!m.visible || m.pointsPx.isEmpty) continue;
      for (int i = 0; i < m.pointsPx.length - 1; i++) {
        canvas.drawLine(
          Offset(m.pointsPx[i].x, m.pointsPx[i].y),
          Offset(m.pointsPx[i + 1].x, m.pointsPx[i + 1].y),
          linePaint,
        );
      }
      for (final p in m.pointsPx) {
        canvas.drawCircle(Offset(p.x, p.y), 4.5, dotPaint);
      }
    }

    for (int i = 0; i < draftPoints.length - 1; i++) {
      canvas.drawLine(
        Offset(draftPoints[i].x, draftPoints[i].y),
        Offset(draftPoints[i + 1].x, draftPoints[i + 1].y),
        draftPaint,
      );
    }
    for (final p in draftPoints) {
      canvas.drawCircle(Offset(p.x, p.y), 5.0, draftPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MeasurementOverlayPainter oldDelegate) => true;
}
