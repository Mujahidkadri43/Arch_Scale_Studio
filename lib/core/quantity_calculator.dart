import 'dart:math' as math;

class QuantityAssumptions {
  final double tileWidthMm;
  final double tileLengthMm;
  final double tileWastePercent;
  final double paintCoverageM2PerLitre;
  final int paintCoats;
  final double plasterThicknessMm;
  final double plasterWastePercent;

  const QuantityAssumptions({
    this.tileWidthMm = 600,
    this.tileLengthMm = 600,
    this.tileWastePercent = 10.0,
    this.paintCoverageM2PerLitre = 10.0,
    this.paintCoats = 2,
    this.plasterThicknessMm = 15.0,
    this.plasterWastePercent = 10.0,
  });
}

class RoomQuantities {
  final double floorAreaM2;
  final double ceilingAreaM2;
  final double grossWallAreaM2;
  final double openingsAreaM2;
  final double netWallAreaM2;
  final double perimeterM;
  final double skirtingLengthM;
  final double roomVolumeM3;
  final int floorTileCountWithWaste;
  final double paintLitresNeeded;
  final double plasterVolumeM3;

  const RoomQuantities({
    required this.floorAreaM2,
    required this.ceilingAreaM2,
    required this.grossWallAreaM2,
    required this.openingsAreaM2,
    required this.netWallAreaM2,
    required this.perimeterM,
    required this.skirtingLengthM,
    required this.roomVolumeM3,
    required this.floorTileCountWithWaste,
    required this.paintLitresNeeded,
    required this.plasterVolumeM3,
  });
}

class QuantityCalculator {
  /// Calculates architectural finish quantities from canonical mm dimensions.
  static RoomQuantities calculateRoom({
    required double floorAreaMm2,
    required double perimeterMm,
    required double wallHeightMm,
    double totalDoorWidthMm = 0.0,
    double totalOpeningsAreaMm2 = 0.0,
    QuantityAssumptions assumptions = const QuantityAssumptions(),
  }) {
    final floorAreaM2 = floorAreaMm2 / 1e6;
    final ceilingAreaM2 = floorAreaM2;
    final perimeterM = perimeterMm / 1000.0;
    final heightM = wallHeightMm / 1000.0;

    final grossWallAreaM2 = perimeterM * heightM;
    final openingsAreaM2 = totalOpeningsAreaMm2 / 1e6;
    final netWallAreaM2 = math.max(0.0, grossWallAreaM2 - openingsAreaM2);
    final skirtingLengthM = math.max(0.0, perimeterM - (totalDoorWidthMm / 1000.0));
    final roomVolumeM3 = floorAreaM2 * heightM;

    final singleTileAreaM2 =
        (assumptions.tileWidthMm / 1000.0) * (assumptions.tileLengthMm / 1000.0);
    final tileMultiplier = 1.0 + (assumptions.tileWastePercent / 100.0);
    final floorTileCount = singleTileAreaM2 > 0
        ? ((floorAreaM2 / singleTileAreaM2) * tileMultiplier).ceil()
        : 0;

    final paintLitres = assumptions.paintCoverageM2PerLitre > 0
        ? (netWallAreaM2 * assumptions.paintCoats) / assumptions.paintCoverageM2PerLitre
        : 0.0;

    final plasterM3 = netWallAreaM2 *
        (assumptions.plasterThicknessMm / 1000.0) *
        (1.0 + assumptions.plasterWastePercent / 100.0);

    return RoomQuantities(
      floorAreaM2: floorAreaM2,
      ceilingAreaM2: ceilingAreaM2,
      grossWallAreaM2: grossWallAreaM2,
      openingsAreaM2: openingsAreaM2,
      netWallAreaM2: netWallAreaM2,
      perimeterM: perimeterM,
      skirtingLengthM: skirtingLengthM,
      roomVolumeM3: roomVolumeM3,
      floorTileCountWithWaste: floorTileCount,
      paintLitresNeeded: paintLitres,
      plasterVolumeM3: plasterM3,
    );
  }

  /// Concrete volume (m^3) for slabs, beams, or columns given mm dimensions.
  static double concreteVolumeM3({
    required double lengthMm,
    required double widthMm,
    required double depthMm,
    double wastePercent = 5.0,
  }) {
    final rawM3 = (lengthMm / 1000.0) * (widthMm / 1000.0) * (depthMm / 1000.0);
    return rawM3 * (1.0 + wastePercent / 100.0);
  }
}
