import 'package:flutter_test/flutter_test.dart';
import 'package:scalestudio/core/geometry_engine.dart';
import 'package:scalestudio/core/quantity_calculator.dart';
import 'package:scalestudio/features/exporting/export_service.dart';
import 'package:scalestudio/features/model_viewer/mesh_metrics.dart';

void main() {
  test('Architectural room quantities compute accurately', () {
    final q = QuantityCalculator.calculateRoom(
      floorAreaMm2: 20e6, // 20 m^2 (5m x 4m)
      perimeterMm: 18000, // 18 m
      wallHeightMm: 3000, // 3 m
      totalDoorWidthMm: 1000,
      totalOpeningsAreaMm2: 4e6, // 4 m^2
    );
    expect(q.floorAreaM2, closeTo(20.0, 1e-6));
    expect(q.netWallAreaM2, closeTo(50.0, 1e-6));
    expect(q.skirtingLengthM, closeTo(17.0, 1e-6));
    expect(q.floorTileCountWithWaste, equals(62));
  });

  test('DXF export contains valid R12 header and LINE entity', () {
    final dxf = ExportService.buildDxfFromSegments([
      (const Point2D(0, 0), const Point2D(1200, 0)),
    ]);
    expect(dxf, contains('ENTITIES'));
    expect(dxf, contains('LINE'));
    expect(dxf, contains('1200.0000'));
  });

  test('Closed unit cube mesh volume and surface area', () {
    final verts = const [
      Point3D(0, 0, 0), Point3D(1, 0, 0), Point3D(1, 1, 0), Point3D(0, 1, 0),
      Point3D(0, 0, 1), Point3D(1, 0, 1), Point3D(1, 1, 1), Point3D(0, 1, 1),
    ];
    final faces = const [
      TriangleFace(0, 2, 1), TriangleFace(0, 3, 2),
      TriangleFace(4, 5, 6), TriangleFace(4, 6, 7),
      TriangleFace(0, 1, 5), TriangleFace(0, 5, 4),
      TriangleFace(2, 3, 7), TriangleFace(2, 7, 6),
      TriangleFace(1, 2, 6), TriangleFace(1, 6, 5),
      TriangleFace(3, 0, 4), TriangleFace(3, 4, 7),
    ];
    final summary = MeshMetrics.analyze(verts, faces);
    expect(summary.surfaceArea, closeTo(6.0, 1e-6));
    expect(summary.signedVolume, closeTo(1.0, 1e-6));
    expect(summary.isClosedManifoldEstimate, isTrue);
  });
}
