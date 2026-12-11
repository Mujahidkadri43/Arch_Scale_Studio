import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:scalestudio/core/calibration_engine.dart';
import 'package:scalestudio/core/geometry_engine.dart';

void main() {
  group('Geometry & Calibration', () {
    test('2-point calibration accurately measures secondary span on same plane', () {
      final cal = CalibrationModel.fromTwoPoints(
        p1: const Point2D(0, 0),
        p2: const Point2D(240, 0),
        actualDistanceMm: 1200.0,
      );
      expect(cal.measureDistanceMm(const Point2D(0, 0), const Point2D(100, 0)), closeTo(500.0, 1e-6));
    });

    test('Drawing scale 1:50 maps 20 mm paper span to 1000 mm real world', () {
      final cal = CalibrationModel.fromDrawingScale(
        scaleDenominator: 50.0,
        pixelsPerPaperMm: 10.0,
      );
      // 20 mm on paper * 10 px/mm = 200 px
      expect(cal.measureDistanceMm(const Point2D(0, 0), const Point2D(200, 0)), closeTo(1000.0, 1e-6));
    });

    test('4-point planar homography corrects perspective trapezoid to true rectangle', () {
      final cal = CalibrationModel.fromPlanarQuad(
        imageQuadPx: const [
          Point2D(100, 100),
          Point2D(500, 120),
          Point2D(540, 420),
          Point2D(80, 400),
        ],
        realWidthMm: 2000.0,
        realHeightMm: 1000.0,
      );
      final topSpan = cal.measureDistanceMm(const Point2D(100, 100), const Point2D(500, 120));
      final leftSpan = cal.measureDistanceMm(const Point2D(100, 100), const Point2D(80, 400));
      expect(topSpan, closeTo(2000.0, 1e-3));
      expect(leftSpan, closeTo(1000.0, 1e-3));
    });

    test('Polygon area, angle, and civil slope calculations', () {
      final rectArea = GeometryEngine.polygonArea(const [
        Point2D(0, 0),
        Point2D(4000, 0),
        Point2D(4000, 3000),
        Point2D(0, 3000),
      ]);
      expect(rectArea, closeTo(12000000.0, 1e-3));
      final angle = GeometryEngine.angleAtVertexRadians(
        const Point2D(1, 0),
        const Point2D(0, 0),
        const Point2D(0, 1),
      );
      expect(angle, closeTo(math.pi / 2, 1e-6));
      expect(GeometryEngine.slopePercentage(250, 10000), closeTo(2.5, 1e-6));
    });
  });
}
