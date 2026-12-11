import 'dart:math' as math;

class Point2D {
  final double x;
  final double y;

  const Point2D(this.x, this.y);

  Map<String, dynamic> toJson() => {'x': x, 'y': y};
  factory Point2D.fromJson(Map<String, dynamic> json) => Point2D(
        (json['x'] as num).toDouble(),
        (json['y'] as num).toDouble(),
      );
}

class Point3D {
  final double x;
  final double y;
  final double z;

  const Point3D(this.x, this.y, this.z);

  Point3D operator -(Point3D other) => Point3D(x - other.x, y - other.y, z - other.z);
  double dot(Point3D other) => x * other.x + y * other.y + z * other.z;
  Point3D cross(Point3D other) => Point3D(
        y * other.z - z * other.y,
        z * other.x - x * other.z,
        x * other.y - y * other.x,
      );
  double get magnitude => math.sqrt(x * x + y * y + z * z);
}

/// Pure mathematical geometry kernel for 2D and 3D architectural measurements.
class GeometryEngine {
  static double distance2D(Point2D a, Point2D b) {
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  static double horizontalDistance2D(Point2D a, Point2D b) => (b.x - a.x).abs();
  static double verticalDistance2D(Point2D a, Point2D b) => (b.y - a.y).abs();

  static double distance3D(Point3D a, Point3D b) => (b - a).magnitude;

  static double polylineLength(List<Point2D> points) {
    if (points.length < 2) return 0.0;
    double total = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      total += distance2D(points[i], points[i + 1]);
    }
    return total;
  }

  static double polygonPerimeter(List<Point2D> vertices) {
    if (vertices.length < 2) return 0.0;
    double perimeter = polylineLength(vertices);
    if (vertices.length >= 3) {
      perimeter += distance2D(vertices.last, vertices.first);
    }
    return perimeter;
  }

  /// Shoelace formula for simple polygon area.
  static double polygonArea(List<Point2D> vertices) {
    if (vertices.length < 3) return 0.0;
    double sum = 0.0;
    for (int i = 0; i < vertices.length; i++) {
      final p1 = vertices[i];
      final p2 = vertices[(i + 1) % vertices.length];
      sum += (p1.x * p2.y) - (p2.x * p1.y);
    }
    return sum.abs() * 0.5;
  }

  static double circleAreaFromRadius(double radius) => math.pi * radius * radius;
  static double circleCircumferenceFromRadius(double radius) => 2.0 * math.pi * radius;

  /// Interior angle (in radians) at vertex [b] formed by segments BA and BC.
  static double angleAtVertexRadians(Point2D a, Point2D b, Point2D c) {
    final bax = a.x - b.x;
    final bay = a.y - b.y;
    final bcx = c.x - b.x;
    final bcy = c.y - b.y;
    final magBA = math.sqrt(bax * bax + bay * bay);
    final magBC = math.sqrt(bcx * bcx + bcy * bcy);
    if (magBA == 0 || magBC == 0) return 0.0;
    final cosTheta = ((bax * bcx + bay * bcy) / (magBA * magBC)).clamp(-1.0, 1.0);
    return math.acos(cosTheta);
  }

  /// Civil engineering slope percentage: (rise / run) * 100.
  static double slopePercentage(double rise, double horizontalRun) {
    if (horizontalRun == 0) return double.infinity;
    return (rise / horizontalRun) * 100.0;
  }

  /// Civil engineering gradient ratio "1 : N" (horizontal run per 1 unit rise).
  static String gradientRatio(double rise, double horizontalRun) {
    if (rise == 0) return 'Flat (0%)';
    final ratio = (horizontalRun / rise).abs();
    return '1 : ${ratio.toStringAsFixed(2)}';
  }

  /// Snap a point to the nearest existing point within [tolerancePx].
  static Point2D snapToPoint(
    Point2D candidate,
    List<Point2D> targets, {
    double tolerancePx = 14.0,
  }) {
    Point2D best = candidate;
    double bestDist = tolerancePx;
    for (final t in targets) {
      final d = distance2D(candidate, t);
      if (d <= bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }
}
