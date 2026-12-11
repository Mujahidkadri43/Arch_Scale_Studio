import '../../core/geometry_engine.dart';

class TriangleFace {
  final int i0;
  final int i1;
  final int i2;
  const TriangleFace(this.i0, this.i1, this.i2);
}

class MeshSummary {
  final double widthX;
  final double depthY;
  final double heightZ;
  final double surfaceArea;
  final double signedVolume;
  final bool isClosedManifoldEstimate;

  const MeshSummary({
    required this.widthX,
    required this.depthY,
    required this.heightZ,
    required this.surfaceArea,
    required this.signedVolume,
    required this.isClosedManifoldEstimate,
  });
}

class MeshMetrics {
  /// Computes bounding box (X, Y, Z), surface area, and closed-mesh volume
  /// using the signed tetrahedron method.
  static MeshSummary analyze(List<Point3D> vertices, List<TriangleFace> faces) {
    if (vertices.isEmpty) {
      return const MeshSummary(
        widthX: 0,
        depthY: 0,
        heightZ: 0,
        surfaceArea: 0,
        signedVolume: 0,
        isClosedManifoldEstimate: false,
      );
    }

    double minX = vertices.first.x, maxX = minX;
    double minY = vertices.first.y, maxY = minY;
    double minZ = vertices.first.z, maxZ = minZ;

    for (final v in vertices) {
      if (v.x < minX) minX = v.x;
      if (v.x > maxX) maxX = v.x;
      if (v.y < minY) minY = v.y;
      if (v.y > maxY) maxY = v.y;
      if (v.z < minZ) minZ = v.z;
      if (v.z > maxZ) maxZ = v.z;
    }

    double area = 0.0;
    double vol6 = 0.0;
    final edgeCounts = <String, int>{};

    for (final f in faces) {
      final v0 = vertices[f.i0];
      final v1 = vertices[f.i1];
      final v2 = vertices[f.i2];
      area += 0.5 * (v1 - v0).cross(v2 - v0).magnitude;
      vol6 += v0.dot(v1.cross(v2));

      for (final pair in [(f.i0, f.i1), (f.i1, f.i2), (f.i2, f.i0)]) {
        final a = pair.$1 < pair.$2 ? pair.$1 : pair.$2;
        final b = pair.$1 < pair.$2 ? pair.$2 : pair.$1;
        final key = '$a-$b';
        edgeCounts[key] = (edgeCounts[key] ?? 0) + 1;
      }
    }

    final isClosed = edgeCounts.isNotEmpty && edgeCounts.values.every((c) => c == 2);

    return MeshSummary(
      widthX: maxX - minX,
      depthY: maxY - minY,
      heightZ: maxZ - minZ,
      surfaceArea: area,
      signedVolume: (vol6 / 6.0).abs(),
      isClosedManifoldEstimate: isClosed,
    );
  }
}
