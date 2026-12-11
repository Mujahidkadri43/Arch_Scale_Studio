import 'package:flutter_test/flutter_test.dart';
import 'package:scalestudio/core/unit_converter.dart';

void main() {
  group('UnitConverter canonical conversions', () {
    test('Length conversions preserve physical value across metric & imperial', () {
      expect(UnitConverter.lengthToMm(1.2, LengthUnit.m), closeTo(1200.0, 1e-6));
      expect(UnitConverter.mmToLength(25.4, LengthUnit.inch), closeTo(1.0, 1e-6));
      expect(UnitConverter.mmToLength(304.8, LengthUnit.feet), closeTo(1.0, 1e-6));
    });

    test('Fractional inch and feet-and-inches formatting', () {
      expect(
        UnitConverter.formatLength(38.1, LengthUnit.fractionalInch),
        equals('1 1/2"'),
      );
      expect(
        UnitConverter.formatLength(304.8 + 152.4, LengthUnit.feetAndInches),
        equals("1' 6\""),
      );
    });

    test('Area and volume conversions', () {
      expect(UnitConverter.mm2ToArea(1e6, AreaUnit.m2), closeTo(1.0, 1e-6));
      expect(UnitConverter.mm3ToVolume(1e9, VolumeUnit.m3), closeTo(1.0, 1e-6));
      expect(UnitConverter.mm3ToVolume(1e6, VolumeUnit.litres), closeTo(1.0, 1e-6));
    });
  });
}
