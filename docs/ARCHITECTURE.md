# ScaleStudio Software Architecture

ScaleStudio follows a modular Clean Architecture split into three layers:

1. **Core Domain (`lib/core/`)**: Pure Dart mathematical kernels (`UnitConverter`, `GeometryEngine`, `HomographyMatrix`, `CalibrationModel`, `QuantityCalculator`, `MaterialCatalog`) with zero UI dependencies. All physical quantities are stored canonically in millimetres (`mm`, `mm²`, `mm³`) and radians so switching between metric and imperial never mutates stored data.
2. **Data & Security (`lib/data/`)**: Local-first SQLite persistence (`DatabaseHelper`, `ProjectRepository`), encrypted credential storage (`SecureConfigService` via Android Keystore / iOS Keychain), and portable JSON backup (`BackupService`).
3. **Presentation & Native Bridges (`lib/features/`, `android/`, `ios/`)**: Responsive Material 3 UI supporting mobile, tablet (`NavigationRail`), landscape, light/dark modes, and `MethodChannel('com.scalestudio.app/ar_bridge')` bridging Kotlin (`ARCore`, `CameraX`) and Swift (`ARKit`, `RoomPlan`).
