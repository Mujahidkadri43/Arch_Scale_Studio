# Build, Signing & Release Instructions

## Prerequisites
- Flutter SDK `>=3.22.0` (Dart `>=3.4.0`)
- Android Studio / Android SDK 34 + JDK 17 (for APK/AAB)
- macOS with Xcode 15+ and CocoaPods (for iOS `.ipa` / TestFlight)

## Local Android Builds
```bash
flutter pub get
flutter test
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
```
For signed release builds, copy your keystore outside Git and create `android/key.properties` (git-ignored) with `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`.

## Local iOS Builds
```bash
cd ios && pod install && cd ..
flutter build ios --release --no-codesign
# For TestFlight / App Store archive with signing:
flutter build ipa --export-options-plist=ios/ExportOptions.plist
```

## GitHub Actions CI/CD Secrets
Configure these repository secrets in GitHub Settings → Secrets and variables → Actions:
- `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`
- `APPLE_CERTIFICATE_BASE64`, `APPLE_PROVISIONING_PROFILE_BASE64`, `APP_STORE_CONNECT_API_KEY_JSON`
