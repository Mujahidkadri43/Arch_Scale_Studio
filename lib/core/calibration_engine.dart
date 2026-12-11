import 'dart:math' as math;
import 'geometry_engine.dart';
import 'homography_solver.dart';

enum CalibrationMethod {
  uncalibrated,
  singleReference,
  multiReference,
  knownObject,
  drawingScaleRatio,
  planarHomography,
}

enum MeasurementProvenance {
  measuredCalibrated,
  measuredLidar,
  measuredArDepth,
  estimatedCameraTracking,
  estimatedSinglePhotoAi,
  manualEntry,
}

class CalibrationValidationResult {
  final double meanErrorPercent;
  final double maxErrorPercent;
  final double estimatedUncertaintyPercent;
  final String qualityLabel;
  final bool isReliable;
  final String advisoryMessage;

  const CalibrationValidationResult({
    required this.meanErrorPercent,
    required this.maxErrorPercent,
    required this.estimatedUncertaintyPercent,
    required this.qualityLabel,
    required this.isReliable,
    required this.advisoryMessage,
  });
}

class CalibrationModel {
  final CalibrationMethod method;
  final double? mmPerPixel;
  final HomographyMatrix? homography;
  final double? drawingScaleDenominator; // e.g. 50 for 1:50
  final double? dpi;
  final DateTime calibratedAt;
  final List<double> validationErrorsPercent;
  final String? referenceLabel;

  const CalibrationModel({
    required this.method,
    this.mmPerPixel,
    this.homography,
    this.drawingScaleDenominator,
    this.dpi,
    required this.calibratedAt,
    this.validationErrorsPercent = const [],
    this.referenceLabel,
  });

  bool get isCalibrated =>
      method != CalibrationMethod.uncalibrated &&
      (mmPerPixel != null || homography != null);

  /// Factory: Two-point reference calibration on photo or drawing.
  factory CalibrationModel.fromTwoPoints({
    required Point2D p1,
    required Point2D p2,
    required double actualDistanceMm,
    CalibrationMethod method = CalibrationMethod.singleReference,
    String? referenceLabel,
  }) {
    final px = GeometryEngine.distance2D(p1, p2);
    if (px < 5.0) {
      throw ArgumentError(
        'Reference points are too close (${px.toStringAsFixed(1)} px). '
        'Select a longer reference span for reliable calibration.',
      );
    }
    if (actualDistanceMm <= 0) {
      throw ArgumentError('Actual reference distance must be greater than zero.');
    }
    return CalibrationModel(
      method: method,
      mmPerPixel: actualDistanceMm / px,
      calibratedAt: DateTime.now(),
      referenceLabel: referenceLabel,
    );
  }

  /// Factory: Architectural drawing scale (e.g. 1:50 at known PDF/image DPI).
  /// Example: 1:50 means 20 mm on paper = 1000 mm real world.
  factory CalibrationModel.fromDrawingScale({
    required double scaleDenominator,
    required double pixelsPerPaperMm,
  }) {
    if (scaleDenominator <= 0 || pixelsPerPaperMm <= 0) {
      throw ArgumentError('Scale denominator and pixels/mm must be positive.');
    }
    final realMmPerPixel = scaleDenominator / pixelsPerPaperMm;
    return CalibrationModel(
      method: CalibrationMethod.drawingScaleRatio,
      mmPerPixel: realMmPerPixel,
      drawingScaleDenominator: scaleDenominator,
      dpi: pixelsPerPaperMm * 25.4,
      calibratedAt: DateTime.now(),
      referenceLabel: '1:${scaleDenominator.toStringAsFixed(scaleDenominator % 1 == 0 ? 0 : 1)}',
    );
  }

  /// Factory: 4-point planar perspective correction.
  factory CalibrationModel.fromPlanarQuad({
    required List<Point2D> imageQuadPx,
    required double realWidthMm,
    required double realHeightMm,
    String? referenceLabel,
  }) {
    final dst = [
      const Point2D(0, 0),
      Point2D(realWidthMm, 0),
      Point2D(realWidthMm, realHeightMm),
      Point2D(0, realHeightMm),
    ];
    final h = HomographyMatrix.compute(imageQuadPx, dst);
    return CalibrationModel(
      method: CalibrationMethod.planarHomography,
      homography: h,
      calibratedAt: DateTime.now(),
      referenceLabel: referenceLabel ?? '4-Point Planar Perspective',
    );
  }

  /// Converts image pixel coordinates to real-world plane coordinates (mm).
  Point2D toWorldMm(Point2D imagePoint) {
    if (!isCalibrated) {
      throw StateError('Cannot measure: image or drawing is not calibrated.');
    }
    if (homography != null) {
      return homography!.transform(imagePoint);
    }
    return Point2D(imagePoint.x * mmPerPixel!, imagePoint.y * mmPerPixel!);
  }

  double measureDistanceMm(Point2D a, Point2D b) {
    return GeometryEngine.distance2D(toWorldMm(a), toWorldMm(b));
  }

  double measurePolygonAreaMm2(List<Point2D> imagePoints) {
    final worldPts = imagePoints.map(toWorldMm).toList();
    return GeometryEngine.polygonArea(worldPts);
  }

  /// Validates calibration against one or more secondary known reference spans.
  CalibrationValidationResult validateAgainstReferences(
    List<({Point2D a, Point2D b, double knownMm})> checks,
  ) {
    if (!isCalibrated || checks.isEmpty) {
      return const CalibrationValidationResult(
        meanErrorPercent: 0,
        maxErrorPercent: 0,
        estimatedUncertaintyPercent: 5.0,
        qualityLabel: 'Unverified',
        isReliable: false,
        advisoryMessage:
            'Add a second known reference dimension on the same plane to verify scale accuracy.',
      );
    }

    final errors = <double>[];
    for (final c in checks) {
      final measured = measureDistanceMm(c.a, c.b);
      final pct = ((measured - c.knownMm).abs() / c.knownMm) * 100.0;
      errors.add(pct);
    }
    final meanErr = errors.reduce((a, b) => a + b) / errors.length;
    final maxErr = errors.reduce(math.max);

    final bool reliable = maxErr <= 2.5;
    final String label = maxErr <= 1.0
        ? 'High'
        : (maxErr <= 2.5 ? 'Moderate' : 'Low — Perspective / Depth Drift');
    final String advisory = reliable
        ? 'Calibration verified on the reference plane (max deviation ${maxErr.toStringAsFixed(2)}%). '
            'Note: objects at different depths require separate calibration.'
        : 'High deviation (${maxErr.toStringAsFixed(2)}%) detected. Use 4-point planar perspective '
            'correction or ensure both reference spans lie on the same plane.';

    return CalibrationValidationResult(
      meanErrorPercent: meanErr,
      maxErrorPercent: maxErr,
      estimatedUncertaintyPercent: math.max(0.5, maxErr),
      qualityLabel: label,
      isReliable: reliable,
      advisoryMessage: advisory,
    );
  }
}
