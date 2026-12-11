import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../../core/unit_converter.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppSettingsController>();
    final s = ctrl.settings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Units & Precision', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        DropdownButtonFormField<LengthUnit>(
          value: s.lengthUnit,
          decoration: const InputDecoration(labelText: 'Default Length Unit'),
          items: LengthUnit.values.map((u) => DropdownMenuItem(value: u, child: Text(u.name))).toList(),
          onChanged: (u) => ctrl.update(s.copyWith(lengthUnit: u)),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<AreaUnit>(
          value: s.areaUnit,
          decoration: const InputDecoration(labelText: 'Default Area Unit'),
          items: AreaUnit.values.map((u) => DropdownMenuItem(value: u, child: Text(u.name))).toList(),
          onChanged: (u) => ctrl.update(s.copyWith(areaUnit: u)),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<VolumeUnit>(
          value: s.volumeUnit,
          decoration: const InputDecoration(labelText: 'Default Volume Unit'),
          items: VolumeUnit.values.map((u) => DropdownMenuItem(value: u, child: Text(u.name))).toList(),
          onChanged: (u) => ctrl.update(s.copyWith(volumeUnit: u)),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<ThemeMode>(
          value: s.themeMode,
          decoration: const InputDecoration(labelText: 'Appearance'),
          items: ThemeMode.values.map((m) => DropdownMenuItem(value: m, child: Text(m.name))).toList(),
          onChanged: (m) => ctrl.update(s.copyWith(themeMode: m)),
        ),
        SwitchListTile(
          title: const Text('Dual Metric + Imperial Display'),
          value: s.showDualUnits,
          onChanged: (v) => ctrl.update(s.copyWith(showDualUnits: v)),
        ),
        SwitchListTile(
          title: const Text('Snap to Points & Edges'),
          value: s.snapEnabled,
          onChanged: (v) => ctrl.update(s.copyWith(snapEnabled: v)),
        ),
        SwitchListTile(
          title: const Text('Advanced Professional Mode'),
          subtitle: const Text('Displays calibration uncertainty, homography RMS, and raw engineering parameters'),
          value: s.advancedMode,
          onChanged: (v) => ctrl.update(s.copyWith(advancedMode: v)),
        ),
        SwitchListTile(
          title: const Text('Auto-Save Projects'),
          value: s.autoSave,
          onChanged: (v) => ctrl.update(s.copyWith(autoSave: v)),
        ),
        SwitchListTile(
          title: const Text('Allow Cloud Upload for AI / Photogrammetry'),
          subtitle: const Text('Off by default. Photos and scans stay 100% local unless enabled.'),
          value: s.cloudUploadConsent,
          onChanged: (v) => ctrl.update(s.copyWith(cloudUploadConsent: v)),
        ),
      ],
    );
  }
}
