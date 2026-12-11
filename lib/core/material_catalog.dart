import 'package:flutter/material.dart';

class ArchitecturalMaterial {
  final String id;
  final String name;
  final String category;
  final Color baseColor;
  final double roughness; // 0.0 (mirror) to 1.0 (matte)
  final double metallic; // 0.0 (dielectric) to 1.0 (metal)
  final double uvScaleMeters;
  final String? albedoTexturePath;
  final String? normalMapPath;
  final bool isEstimated;

  const ArchitecturalMaterial({
    required this.id,
    required this.name,
    required this.category,
    required this.baseColor,
    required this.roughness,
    required this.metallic,
    this.uvScaleMeters = 1.0,
    this.albedoTexturePath,
    this.normalMapPath,
    this.isEstimated = false,
  });

  ArchitecturalMaterial copyWith({
    Color? baseColor,
    double? roughness,
    double? metallic,
    double? uvScaleMeters,
    bool? isEstimated,
  }) {
    return ArchitecturalMaterial(
      id: id,
      name: name,
      category: category,
      baseColor: baseColor ?? this.baseColor,
      roughness: roughness ?? this.roughness,
      metallic: metallic ?? this.metallic,
      uvScaleMeters: uvScaleMeters ?? this.uvScaleMeters,
      albedoTexturePath: albedoTexturePath,
      normalMapPath: normalMapPath,
      isEstimated: isEstimated ?? this.isEstimated,
    );
  }
}

class MaterialCatalog {
  static List<ArchitecturalMaterial> defaultMaterials() => const [
        ArchitecturalMaterial(id: 'mat_concrete', name: 'Cast-in-Place Concrete', category: 'Concrete', baseColor: Color(0xFF9CA3AF), roughness: 0.85, metallic: 0.0, uvScaleMeters: 2.0),
        ArchitecturalMaterial(id: 'mat_plaster', name: 'Cement Plaster', category: 'Cement plaster', baseColor: Color(0xFFD6D3D1), roughness: 0.90, metallic: 0.0, uvScaleMeters: 1.5),
        ArchitecturalMaterial(id: 'mat_brick', name: 'Clay Facing Brick', category: 'Brick', baseColor: Color(0xFF9A3412), roughness: 0.82, metallic: 0.0, uvScaleMeters: 1.2),
        ArchitecturalMaterial(id: 'mat_stone', name: 'Natural Limestone', category: 'Natural stone', baseColor: Color(0xFFD6C7B2), roughness: 0.72, metallic: 0.0, uvScaleMeters: 1.8),
        ArchitecturalMaterial(id: 'mat_marble', name: 'Carrara Polished Marble', category: 'Marble', baseColor: Color(0xFFF3F4F6), roughness: 0.15, metallic: 0.0, uvScaleMeters: 1.2),
        ArchitecturalMaterial(id: 'mat_ceramic', name: 'Glazed Ceramic Tile 600x600', category: 'Ceramic tiles', baseColor: Color(0xFFE5E7EB), roughness: 0.25, metallic: 0.0, uvScaleMeters: 0.6),
        ArchitecturalMaterial(id: 'mat_porcelain', name: 'Matte Porcelain Tile 600x1200', category: 'Porcelain tiles', baseColor: Color(0xFFCBD5E1), roughness: 0.45, metallic: 0.0, uvScaleMeters: 1.2),
        ArchitecturalMaterial(id: 'mat_timber', name: 'Structural Timber', category: 'Timber', baseColor: Color(0xFFA16207), roughness: 0.68, metallic: 0.0, uvScaleMeters: 1.5),
        ArchitecturalMaterial(id: 'mat_wood', name: 'Natural Oak Finish', category: 'Natural wood', baseColor: Color(0xFFB48352), roughness: 0.50, metallic: 0.0, uvScaleMeters: 1.0),
        ArchitecturalMaterial(id: 'mat_glass', name: 'Clear Architectural Glass', category: 'Glass', baseColor: Color(0xFFBAE6FD), roughness: 0.05, metallic: 0.05, uvScaleMeters: 1.0),
        ArchitecturalMaterial(id: 'mat_aluminium', name: 'Anodized Aluminium', category: 'Aluminium', baseColor: Color(0xFFCBD5E1), roughness: 0.28, metallic: 0.90, uvScaleMeters: 1.0),
        ArchitecturalMaterial(id: 'mat_steel', name: 'Brushed Structural Steel', category: 'Steel', baseColor: Color(0xFF64748B), roughness: 0.35, metallic: 0.95, uvScaleMeters: 1.0),
        ArchitecturalMaterial(id: 'mat_gypsum', name: 'Gypsum Board', category: 'Gypsum', baseColor: Color(0xFFF8FAFC), roughness: 0.88, metallic: 0.0, uvScaleMeters: 2.4),
        ArchitecturalMaterial(id: 'mat_paint', name: 'Interior Eggshell Paint', category: 'Paint', baseColor: Color(0xFFF1F5F9), roughness: 0.60, metallic: 0.0, uvScaleMeters: 2.0),
        ArchitecturalMaterial(id: 'mat_carpet', name: 'Commercial Loop Carpet', category: 'Carpet', baseColor: Color(0xFF475569), roughness: 0.95, metallic: 0.0, uvScaleMeters: 1.0),
        ArchitecturalMaterial(id: 'mat_fabric', name: 'Acoustic Wall Fabric', category: 'Fabric', baseColor: Color(0xFF6B7280), roughness: 0.92, metallic: 0.0, uvScaleMeters: 0.8),
      ];
}
