import 'dart:convert';
import 'calibration_engine.dart';
import 'geometry_engine.dart';

enum MeasurementToolType {
  pointToPoint,
  horizontal,
  vertical,
  diagonal,
  polyline,
  perimeter,
  rectangleArea,
  polygonArea,
  circle,
  angle,
  wallThickness,
  height,
}

class ProjectModel {
  final String id;
  final String name;
  final String clientName;
  final String location;
  final String projectNumber;
  final String description;
  final String projectType;
  final String notes;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProjectModel({
    required this.id,
    required this.name,
    this.clientName = '',
    this.location = '',
    this.projectNumber = '',
    this.description = '',
    this.projectType = 'Architectural',
    this.notes = '',
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  ProjectModel copyWith({
    String? name,
    String? clientName,
    String? location,
    String? projectNumber,
    String? description,
    String? projectType,
    String? notes,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return ProjectModel(
      id: id,
      name: name ?? this.name,
      clientName: clientName ?? this.clientName,
      location: location ?? this.location,
      projectNumber: projectNumber ?? this.projectNumber,
      description: description ?? this.description,
      projectType: projectType ?? this.projectType,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'client_name': clientName,
        'location': location,
        'project_number': projectNumber,
        'description': description,
        'project_type': projectType,
        'notes': notes,
        'is_archived': isArchived ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory ProjectModel.fromMap(Map<String, dynamic> m) => ProjectModel(
        id: m['id'] as String,
        name: m['name'] as String,
        clientName: (m['client_name'] as String?) ?? '',
        location: (m['location'] as String?) ?? '',
        projectNumber: (m['project_number'] as String?) ?? '',
        description: (m['description'] as String?) ?? '',
        projectType: (m['project_type'] as String?) ?? 'Architectural',
        notes: (m['notes'] as String?) ?? '',
        isArchived: (m['is_archived'] as int? ?? 0) == 1,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}

class MeasurementRecord {
  final String id;
  final String projectId;
  final String? spaceLabel;
  final String label;
  final MeasurementToolType toolType;
  final MeasurementProvenance provenance;
  final double valueCanonical; // mm for length, mm^2 for area, radians for angle
  final double? uncertaintyPercent;
  final List<Point2D> pointsPx;
  final int colorArgb;
  final bool visible;
  final String notes;
  final DateTime createdAt;

  const MeasurementRecord({
    required this.id,
    required this.projectId,
    this.spaceLabel,
    required this.label,
    required this.toolType,
    required this.provenance,
    required this.valueCanonical,
    this.uncertaintyPercent,
    this.pointsPx = const [],
    this.colorArgb = 0xFF0077B6,
    this.visible = true,
    this.notes = '',
    required this.createdAt,
  });

  bool get isArea =>
      toolType == MeasurementToolType.rectangleArea ||
      toolType == MeasurementToolType.polygonArea;

  bool get isAngle => toolType == MeasurementToolType.angle;

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'space_label': spaceLabel,
        'label': label,
        'tool_type': toolType.name,
        'provenance': provenance.name,
        'value_canonical': valueCanonical,
        'uncertainty_percent': uncertaintyPercent,
        'points_json': jsonEncode(pointsPx.map((p) => p.toJson()).toList()),
        'color_argb': colorArgb,
        'visible': visible ? 1 : 0,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  factory MeasurementRecord.fromMap(Map<String, dynamic> m) {
    final ptsRaw = (jsonDecode(m['points_json'] as String? ?? '[]') as List)
        .cast<Map<String, dynamic>>();
    return MeasurementRecord(
      id: m['id'] as String,
      projectId: m['project_id'] as String,
      spaceLabel: m['space_label'] as String?,
      label: m['label'] as String,
      toolType: MeasurementToolType.values.byName(m['tool_type'] as String),
      provenance: MeasurementProvenance.values.byName(m['provenance'] as String),
      valueCanonical: (m['value_canonical'] as num).toDouble(),
      uncertaintyPercent: (m['uncertainty_percent'] as num?)?.toDouble(),
      pointsPx: ptsRaw.map(Point2D.fromJson).toList(),
      colorArgb: m['color_argb'] as int? ?? 0xFF0077B6,
      visible: (m['visible'] as int? ?? 1) == 1,
      notes: (m['notes'] as String?) ?? '',
      createdAt: DateTime.parse(m['created_at'] as String),
    );
  }
}
