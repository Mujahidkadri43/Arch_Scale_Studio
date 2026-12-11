# ScaleStudio — Architectural Measurement & 3D Scanning Application

ScaleStudio is a modular, offline-first Flutter + native Android (Kotlin / ARCore / CameraX) + native iOS (Swift / ARKit / RoomPlan / RealityKit) application for architects, civil/structural/MEP engineers, quantity surveyors, and interior designers.

## Key Capabilities
- **Project Management**: SQLite-backed Projects → Buildings → Floors → Rooms with auto-save, duplicate, archive, backup, and PDF reporting.
- **Photo Measurement & Calibration**: Single-reference 2-point calibration, multi-reference validation with uncertainty estimation, and 4-point planar homography perspective correction. Refuses to fabricate measurements on uncalibrated photos.
- **Drawing Scale Measurement**: PDF/PNG/JPG architectural plans with preset scales (`1:1` to `1:200`) and custom scales (`1:N`), plus paper-span verification.
- **Live AR Measurement**: Native Kotlin (`ARCore` + Depth API) and Swift (`ARKit` + LiDAR + `RoomPlan`) bridges with automatic device capability detection and photo fallback for non-AR devices.
- **Architectural & Engineering Tools**: Room area/volume, tile/paint/plaster/skirting/concrete quantity calculator, civil slope/gradient, structural elements, and MEP routing documentation.
- **3D Scanning & Material Library**: Mode A (Single-Photo AI via replaceable provider interface, explicitly tagged approximate), Mode B (Multi-Photo Photogrammetry / COLMAP pipeline), Mode C (Live LiDAR/Depth Scan), 16 PBR architectural materials, and closed-mesh volume/area metrics.
- **Exports**: Architectural PDF reports, CSV, ASCII DXF (R12), Wavefront OBJ, and ASCII STL.

## Quick Start
```bash
flutter pub get
flutter test
python3 scripts/verify_algorithms.py
```

## Building Android APK / AAB & iOS Archive
See `docs/BUILD_AND_RELEASE.md` for local build commands and GitHub Actions CI/CD secret configuration.
