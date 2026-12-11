# Known Limitations & External Dependencies

1. **DWG Proprietary Format**: Native DWG parsing requires a licensed commercial SDK (e.g., Open Design Alliance Teigha or Autodesk Platform Services conversion API). ScaleStudio includes native ASCII DXF export and an adapter endpoint in `.env.example` for licensed DWG conversion.
2. **Single-Photo AI-to-3D (Mode A)**: Requires an external GPU inference endpoint or API key configured by the user in Settings. Outputs are strictly flagged as approximate geometry.
3. **Multi-Photo Photogrammetry (Mode B)**: Full dense MVS reconstruction (COLMAP / OpenMVS) requires desktop/cloud GPU processing; the mobile app provides capture guidance and job submission hooks without uploading photos unless the user explicitly enables cloud upload consent.
4. **Hardware-Dependent AR & LiDAR**: Apple RoomPlan requires iOS 16+ on LiDAR-equipped iPhone Pro / iPad Pro devices. Devices without LiDAR or ARCore Depth automatically fall back to calibrated photo measurement.
5. **Binary Compilation**: Compiled `.apk`, `.aab`, and `.ipa` binaries must be built via the included GitHub Actions workflows or a local Flutter + Android SDK / Xcode environment.
