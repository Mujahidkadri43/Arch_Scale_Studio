import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/geometry_engine.dart';
import '../../core/measurement_models.dart';
import '../model_viewer/mesh_metrics.dart';

class ExportService {
  static Future<File> exportProjectPdfReport({
    required ProjectModel project,
    required List<MeasurementRecord> measurements,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'ScaleStudio Architectural Measurement Report',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text('Project: ${project.name} (${project.projectNumber})'),
          pw.Text('Client: ${project.clientName} | Location: ${project.location}'),
          pw.Text('Type: ${project.projectType} | Generated: ${DateTime.now().toIso8601String()}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const ['Label', 'Tool', 'Canonical Value', 'Source / Provenance', 'Uncertainty (%)'],
            data: measurements.map((m) => [
                  m.label,
                  m.toolType.name,
                  m.valueCanonical.toStringAsFixed(2),
                  m.provenance.name,
                  m.uncertaintyPercent?.toStringAsFixed(2) ?? '—',
                ]).toList(),
          ),
        ],
      ),
    );
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/scalestudio_${project.id}.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static Future<File> exportMeasurementsCsv(
    String projectName,
    List<MeasurementRecord> measurements,
  ) async {
    final rows = <List<dynamic>>[
      ['ID', 'Label', 'Tool', 'CanonicalValue', 'Provenance', 'UncertaintyPct', 'CreatedAt'],
      ...measurements.map((m) => [
            m.id,
            m.label,
            m.toolType.name,
            m.valueCanonical,
            m.provenance.name,
            m.uncertaintyPercent ?? '',
            m.createdAt.toIso8601String(),
          ]),
    ];
    final csvStr = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/${projectName.replaceAll(" ", "_")}_measurements.csv');
    await file.writeAsString(csvStr);
    return file;
  }

  /// Generates a valid ASCII DXF (AC1009 / R12) containing 2D LINE entities in mm.
  static String buildDxfFromSegments(List<(Point2D, Point2D)> segments) {
    final buf = StringBuffer()
      ..writeln('0
SECTION
2
HEADER
9
\$INSUNITS
70
4
0
ENDSEC')
      ..writeln('0
SECTION
2
ENTITIES');
    for (final seg in segments) {
      buf
        ..writeln('0
LINE
8
SCALESTUDIO_MEASUREMENTS')
        ..writeln('10
${seg.$1.x.toStringAsFixed(4)}
20
${seg.$1.y.toStringAsFixed(4)}
30
0.0')
        ..writeln('11
${seg.$2.x.toStringAsFixed(4)}
21
${seg.$2.y.toStringAsFixed(4)}
31
0.0');
    }
    buf.writeln('0
ENDSEC
0
EOF');
    return buf.toString();
  }

  /// Generates Wavefront OBJ text for a triangulated 3D mesh.
  static String buildObjMesh(List<Point3D> vertices, List<TriangleFace> faces, {String? mtlFile}) {
    final buf = StringBuffer('# Exported by ScaleStudio
');
    if (mtlFile != null) buf.writeln('mtllib $mtlFile');
    for (final v in vertices) {
      buf.writeln('v ${v.x.toStringAsFixed(5)} ${v.y.toStringAsFixed(5)} ${v.z.toStringAsFixed(5)}');
    }
    for (final f in faces) {
      buf.writeln('f ${f.i0 + 1} ${f.i1 + 1} ${f.i2 + 1}');
    }
    return buf.toString();
  }

  /// Generates ASCII STL for geometry-only 3D export.
  static String buildAsciiStl(String solidName, List<Point3D> vertices, List<TriangleFace> faces) {
    final buf = StringBuffer('solid $solidName
');
    for (final f in faces) {
      final v0 = vertices[f.i0];
      final v1 = vertices[f.i1];
      final v2 = vertices[f.i2];
      final n = (v1 - v0).cross(v2 - v0);
      final mag = n.magnitude == 0 ? 1.0 : n.magnitude;
      buf
        ..writeln('  facet normal ${(n.x / mag).toStringAsFixed(6)} ${(n.y / mag).toStringAsFixed(6)} ${(n.z / mag).toStringAsFixed(6)}')
        ..writeln('    outer loop')
        ..writeln('      vertex ${v0.x} ${v0.y} ${v0.z}')
        ..writeln('      vertex ${v1.x} ${v1.y} ${v1.z}')
        ..writeln('      vertex ${v2.x} ${v2.y} ${v2.z}')
        ..writeln('    endloop')
        ..writeln('  endfacet');
    }
    buf.writeln('endsolid $solidName');
    return buf.toString();
  }
}
