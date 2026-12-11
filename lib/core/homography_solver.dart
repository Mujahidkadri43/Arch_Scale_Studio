import 'dart:math' as math;
import 'geometry_engine.dart';

/// Computes a 3x3 planar homography matrix H mapping 4 image points (pixels)
/// to 4 known real-world planar coordinates (mm), solving perspective distortion
/// for planar facades, floors, walls, and architectural drawings.
class HomographyMatrix {
  /// Row-major 3x3 matrix [h00, h01, h02, h10, h11, h12, h20, h21, h22].
  final List<double> m;

  const HomographyMatrix(this.m) : assert(m.length == 9);

  Point2D transform(Point2D p) {
    final w = m[6] * p.x + m[7] * p.y + m[8];
    if (w.abs() < 1e-12) {
      throw StateError('Degenerate homography projection (w ≈ 0).');
    }
    final x = (m[0] * p.x + m[1] * p.y + m[2]) / w;
    final y = (m[3] * p.x + m[4] * p.y + m[5]) / w;
    return Point2D(x, y);
  }

  /// Computes a homography from 4 non-collinear point correspondences.
  static HomographyMatrix compute(List<Point2D> src, List<Point2D> dst) {
    if (src.length != 4 || dst.length != 4) {
      throw ArgumentError('Exactly 4 point correspondences are required.');
    }

    // Build 8x8 linear system A * h = b with h22 = 1.
    final a = List.generate(8, (_) => List<double>.filled(8, 0.0));
    final b = List<double>.filled(8, 0.0);

    for (int i = 0; i < 4; i++) {
      final sx = src[i].x;
      final sy = src[i].y;
      final dx = dst[i].x;
      final dy = dst[i].y;

      final r1 = i * 2;
      a[r1][0] = sx;
      a[r1][1] = sy;
      a[r1][2] = 1.0;
      a[r1][6] = -dx * sx;
      a[r1][7] = -dx * sy;
      b[r1] = dx;

      final r2 = r1 + 1;
      a[r2][3] = sx;
      a[r2][4] = sy;
      a[r2][5] = 1.0;
      a[r2][6] = -dy * sx;
      a[r2][7] = -dy * sy;
      b[r2] = dy;
    }

    final h = _solveLinearSystem(a, b);
    return HomographyMatrix([...h, 1.0]);
  }

  static List<double> _solveLinearSystem(List<List<double>> a, List<double> b) {
    final n = b.length;
    final aug = List.generate(n, (i) => [...a[i], b[i]]);

    for (int col = 0; col < n; col++) {
      int pivot = col;
      double maxVal = aug[col][col].abs();
      for (int row = col + 1; row < n; row++) {
        if (aug[row][col].abs() > maxVal) {
          maxVal = aug[row][col].abs();
          pivot = row;
        }
      }
      if (maxVal < 1e-10) {
        throw StateError(
          'Points are collinear or degenerate; cannot compute planar homography.',
        );
      }
      if (pivot != col) {
        final tmp = aug[col];
        aug[col] = aug[pivot];
        aug[pivot] = tmp;
      }

      final diag = aug[col][col];
      for (int j = col; j <= n; j++) {
        aug[col][j] /= diag;
      }
      for (int row = 0; row < n; row++) {
        if (row == col) continue;
        final factor = aug[row][col];
        for (int j = col; j <= n; j++) {
          aug[row][j] -= factor * aug[col][j];
        }
      }
    }

    return List<double>.generate(n, (i) => aug[i][n]);
  }

  /// Computes root-mean-square reprojection error across validation points (in mm).
  double rmsErrorMm(List<Point2D> src, List<Point2D> expectedDst) {
    double sumSq = 0.0;
    for (int i = 0; i < src.length; i++) {
      final projected = transform(src[i]);
      final err = GeometryEngine.distance2D(projected, expectedDst[i]);
      sumSq += err * err;
    }
    return math.sqrt(sumSq / src.length);
  }
}
