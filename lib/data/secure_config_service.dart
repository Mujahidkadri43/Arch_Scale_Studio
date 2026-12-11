import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores optional external API credentials in Android Keystore / iOS Keychain.
/// Private keys are NEVER bundled in source control.
class SecureConfigService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const keyAi3dApiKey = 'scalestudio_ai_3d_api_key';
  static const keyPhotogrammetryApiKey = 'scalestudio_photogrammetry_api_key';
  static const keyCadConverterApiKey = 'scalestudio_cad_converter_api_key';

  Future<void> saveKey(String key, String value) =>
      _storage.write(key: key, value: value.trim());

  Future<String?> readKey(String key) => _storage.read(key: key);

  Future<void> deleteKey(String key) => _storage.delete(key: key);
}
