import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'unit_converter.dart';

class AppSettings {
  final LengthUnit lengthUnit;
  final AreaUnit areaUnit;
  final VolumeUnit volumeUnit;
  final AngleUnit angleUnit;
  final int decimalPrecision;
  final int fractionDenominator;
  final double defaultDrawingScale;
  final bool showDualUnits;
  final bool showGrid;
  final bool snapEnabled;
  final bool autoSave;
  final bool advancedMode;
  final bool soundFeedback;
  final bool hapticFeedback;
  final bool leftHandedControls;
  final bool cloudUploadConsent;
  final ThemeMode themeMode;
  final Color defaultAnnotationColor;

  const AppSettings({
    this.lengthUnit = LengthUnit.mm,
    this.areaUnit = AreaUnit.m2,
    this.volumeUnit = VolumeUnit.m3,
    this.angleUnit = AngleUnit.degrees,
    this.decimalPrecision = 2,
    this.fractionDenominator = 16,
    this.defaultDrawingScale = 50.0,
    this.showDualUnits = false,
    this.showGrid = true,
    this.snapEnabled = true,
    this.autoSave = true,
    this.advancedMode = false,
    this.soundFeedback = false,
    this.hapticFeedback = true,
    this.leftHandedControls = false,
    this.cloudUploadConsent = false,
    this.themeMode = ThemeMode.system,
    this.defaultAnnotationColor = const Color(0xFF0077B6),
  });

  AppSettings copyWith({
    LengthUnit? lengthUnit,
    AreaUnit? areaUnit,
    VolumeUnit? volumeUnit,
    AngleUnit? angleUnit,
    int? decimalPrecision,
    int? fractionDenominator,
    double? defaultDrawingScale,
    bool? showDualUnits,
    bool? showGrid,
    bool? snapEnabled,
    bool? autoSave,
    bool? advancedMode,
    bool? soundFeedback,
    bool? hapticFeedback,
    bool? leftHandedControls,
    bool? cloudUploadConsent,
    ThemeMode? themeMode,
    Color? defaultAnnotationColor,
  }) {
    return AppSettings(
      lengthUnit: lengthUnit ?? this.lengthUnit,
      areaUnit: areaUnit ?? this.areaUnit,
      volumeUnit: volumeUnit ?? this.volumeUnit,
      angleUnit: angleUnit ?? this.angleUnit,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      fractionDenominator: fractionDenominator ?? this.fractionDenominator,
      defaultDrawingScale: defaultDrawingScale ?? this.defaultDrawingScale,
      showDualUnits: showDualUnits ?? this.showDualUnits,
      showGrid: showGrid ?? this.showGrid,
      snapEnabled: snapEnabled ?? this.snapEnabled,
      autoSave: autoSave ?? this.autoSave,
      advancedMode: advancedMode ?? this.advancedMode,
      soundFeedback: soundFeedback ?? this.soundFeedback,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      leftHandedControls: leftHandedControls ?? this.leftHandedControls,
      cloudUploadConsent: cloudUploadConsent ?? this.cloudUploadConsent,
      themeMode: themeMode ?? this.themeMode,
      defaultAnnotationColor:
          defaultAnnotationColor ?? this.defaultAnnotationColor,
    );
  }
}

class AppSettingsController extends ChangeNotifier {
  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _settings = AppSettings(
      lengthUnit: LengthUnit.values[prefs.getInt('lengthUnit') ?? 0],
      areaUnit: AreaUnit.values[prefs.getInt('areaUnit') ?? 2],
      volumeUnit: VolumeUnit.values[prefs.getInt('volumeUnit') ?? 1],
      angleUnit: AngleUnit.values[prefs.getInt('angleUnit') ?? 0],
      decimalPrecision: prefs.getInt('decimalPrecision') ?? 2,
      fractionDenominator: prefs.getInt('fractionDenominator') ?? 16,
      defaultDrawingScale: prefs.getDouble('defaultDrawingScale') ?? 50.0,
      showDualUnits: prefs.getBool('showDualUnits') ?? false,
      showGrid: prefs.getBool('showGrid') ?? true,
      snapEnabled: prefs.getBool('snapEnabled') ?? true,
      autoSave: prefs.getBool('autoSave') ?? true,
      advancedMode: prefs.getBool('advancedMode') ?? false,
      hapticFeedback: prefs.getBool('hapticFeedback') ?? true,
      leftHandedControls: prefs.getBool('leftHandedControls') ?? false,
      cloudUploadConsent: prefs.getBool('cloudUploadConsent') ?? false,
      themeMode: ThemeMode.values[prefs.getInt('themeMode') ?? 0],
    );
    notifyListeners();
  }

  Future<void> update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('lengthUnit', next.lengthUnit.index);
    await prefs.setInt('areaUnit', next.areaUnit.index);
    await prefs.setInt('volumeUnit', next.volumeUnit.index);
    await prefs.setInt('angleUnit', next.angleUnit.index);
    await prefs.setInt('decimalPrecision', next.decimalPrecision);
    await prefs.setInt('fractionDenominator', next.fractionDenominator);
    await prefs.setDouble('defaultDrawingScale', next.defaultDrawingScale);
    await prefs.setBool('showDualUnits', next.showDualUnits);
    await prefs.setBool('showGrid', next.showGrid);
    await prefs.setBool('snapEnabled', next.snapEnabled);
    await prefs.setBool('autoSave', next.autoSave);
    await prefs.setBool('advancedMode', next.advancedMode);
    await prefs.setBool('hapticFeedback', next.hapticFeedback);
    await prefs.setBool('leftHandedControls', next.leftHandedControls);
    await prefs.setBool('cloudUploadConsent', next.cloudUploadConsent);
    await prefs.setInt('themeMode', next.themeMode.index);
  }
}
