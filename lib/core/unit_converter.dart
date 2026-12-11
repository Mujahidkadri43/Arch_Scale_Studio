import 'dart:math' as math;

enum LengthUnit { mm, cm, m, km, inch, decimalInch, fractionalInch, feet, feetAndInches }

enum AreaUnit { mm2, cm2, m2, ft2, in2, acres, hectares }

enum VolumeUnit { cm3, m3, in3, ft3, litres }

enum AngleUnit { degrees, radians }

/// Canonical internal storage:
/// - Length: millimetres (mm)
/// - Area: square millimetres (mm^2)
/// - Volume: cubic millimetres (mm^3)
/// - Angle: radians (rad)
/// Changing display units never mutates stored physical values.
class UnitConverter {
  static const double mmPerInch = 25.4;
  static const double mmPerFoot = 304.8;
  static const double mm2PerIn2 = 645.16;
  static const double mm2PerFt2 = 92903.04;
  static const double mm2PerAcre = 4046856422.4;
  static const double mm2PerHectare = 10000000000.0;
  static const double mm3PerCm3 = 1000.0;
  static const double mm3PerM3 = 1e9;
  static const double mm3PerIn3 = 16387.064;
  static const double mm3PerFt3 = 28316846.592;
  static const double mm3PerLitre = 1e6;

  static double lengthToMm(double value, LengthUnit unit) {
    switch (unit) {
      case LengthUnit.mm:
        return value;
      case LengthUnit.cm:
        return value * 10.0;
      case LengthUnit.m:
        return value * 1000.0;
      case LengthUnit.km:
        return value * 1000000.0;
      case LengthUnit.inch:
      case LengthUnit.decimalInch:
      case LengthUnit.fractionalInch:
        return value * mmPerInch;
      case LengthUnit.feet:
      case LengthUnit.feetAndInches:
        return value * mmPerFoot;
    }
  }

  static double mmToLength(double mm, LengthUnit unit) {
    switch (unit) {
      case LengthUnit.mm:
        return mm;
      case LengthUnit.cm:
        return mm / 10.0;
      case LengthUnit.m:
        return mm / 1000.0;
      case LengthUnit.km:
        return mm / 1000000.0;
      case LengthUnit.inch:
      case LengthUnit.decimalInch:
      case LengthUnit.fractionalInch:
        return mm / mmPerInch;
      case LengthUnit.feet:
      case LengthUnit.feetAndInches:
        return mm / mmPerFoot;
    }
  }

  static String formatLength(
    double mm,
    LengthUnit unit, {
    int precision = 2,
    int fractionDenominator = 16,
  }) {
    if (unit == LengthUnit.fractionalInch) {
      return _formatFractionalInches(mm / mmPerInch, fractionDenominator);
    }
    if (unit == LengthUnit.feetAndInches) {
      return _formatFeetAndInches(mm / mmPerInch, fractionDenominator);
    }
    final converted = mmToLength(mm, unit);
    return '${converted.toStringAsFixed(precision)} ${lengthSymbol(unit)}';
  }

  static String formatDualLength(
    double mm, {
    LengthUnit metricUnit = LengthUnit.mm,
    LengthUnit imperialUnit = LengthUnit.feetAndInches,
    int precision = 1,
  }) {
    return '${formatLength(mm, metricUnit, precision: precision)} '
        '(${formatLength(mm, imperialUnit, precision: precision)})';
  }

  static String _formatFractionalInches(double inches, int maxDenom) {
    final sign = inches < 0 ? '-' : '';
    final absVal = inches.abs();
    int whole = absVal.floor();
    int num = ((absVal - whole) * maxDenom).round();
    int den = maxDenom;
    if (num == den) {
      whole += 1;
      num = 0;
    }
    if (num == 0) {
      return '$sign$whole"';
    }
    final g = _gcd(num, den);
    num ~/= g;
    den ~/= g;
    return whole == 0 ? '$sign$num/$den"' : '$sign$whole $num/$den"';
  }

  static String _formatFeetAndInches(double totalInches, int maxDenom) {
    final sign = totalInches < 0 ? '-' : '';
    final absIn = totalInches.abs();
    int feet = (absIn / 12.0).floor();
    double remInches = absIn - (feet * 12.0);
    int wholeIn = remInches.floor();
    int num = ((remInches - wholeIn) * maxDenom).round();
    int den = maxDenom;
    if (num == den) {
      wholeIn += 1;
      num = 0;
    }
    if (wholeIn == 12) {
      feet += 1;
      wholeIn = 0;
    }
    if (num == 0) {
      return "$sign$feet' $wholeIn\"";
    }
    final g = _gcd(num, den);
    num ~/= g;
    den ~/= g;
    return "$sign$feet' $wholeIn $num/$den\"";
  }

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  static String lengthSymbol(LengthUnit unit) {
    switch (unit) {
      case LengthUnit.mm:
        return 'mm';
      case LengthUnit.cm:
        return 'cm';
      case LengthUnit.m:
        return 'm';
      case LengthUnit.km:
        return 'km';
      case LengthUnit.inch:
      case LengthUnit.decimalInch:
      case LengthUnit.fractionalInch:
        return 'in';
      case LengthUnit.feet:
      case LengthUnit.feetAndInches:
        return 'ft';
    }
  }

  static double mm2ToArea(double mm2, AreaUnit unit) {
    switch (unit) {
      case AreaUnit.mm2:
        return mm2;
      case AreaUnit.cm2:
        return mm2 / 100.0;
      case AreaUnit.m2:
        return mm2 / 1e6;
      case AreaUnit.ft2:
        return mm2 / mm2PerFt2;
      case AreaUnit.in2:
        return mm2 / mm2PerIn2;
      case AreaUnit.acres:
        return mm2 / mm2PerAcre;
      case AreaUnit.hectares:
        return mm2 / mm2PerHectare;
    }
  }

  static String formatArea(double mm2, AreaUnit unit, {int precision = 2}) {
    final value = mm2ToArea(mm2, unit);
    const symbols = {
      AreaUnit.mm2: 'mm²',
      AreaUnit.cm2: 'cm²',
      AreaUnit.m2: 'm²',
      AreaUnit.ft2: 'ft²',
      AreaUnit.in2: 'in²',
      AreaUnit.acres: 'ac',
      AreaUnit.hectares: 'ha',
    };
    return '${value.toStringAsFixed(precision)} ${symbols[unit]}';
  }

  static double mm3ToVolume(double mm3, VolumeUnit unit) {
    switch (unit) {
      case VolumeUnit.cm3:
        return mm3 / mm3PerCm3;
      case VolumeUnit.m3:
        return mm3 / mm3PerM3;
      case VolumeUnit.in3:
        return mm3 / mm3PerIn3;
      case VolumeUnit.ft3:
        return mm3 / mm3PerFt3;
      case VolumeUnit.litres:
        return mm3 / mm3PerLitre;
    }
  }

  static String formatVolume(double mm3, VolumeUnit unit, {int precision = 3}) {
    final value = mm3ToVolume(mm3, unit);
    const symbols = {
      VolumeUnit.cm3: 'cm³',
      VolumeUnit.m3: 'm³',
      VolumeUnit.in3: 'in³',
      VolumeUnit.ft3: 'ft³',
      VolumeUnit.litres: 'L',
    };
    return '${value.toStringAsFixed(precision)} ${symbols[unit]}';
  }

  static double radiansToDegrees(double rad) => rad * 180.0 / math.pi;
  static double degreesToRadians(double deg) => deg * math.pi / 180.0;

  static String formatAngle(double radians, AngleUnit unit, {int precision = 1}) {
    if (unit == AngleUnit.radians) {
      return '${radians.toStringAsFixed(precision + 2)} rad';
    }
    return '${radiansToDegrees(radians).toStringAsFixed(precision)}°';
  }
}
