import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _keyGeminiApiKey = 'gemini_api_key';
  static const _keyMigrated = 'gemini_migrated';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getGeminiApiKey() => _storage.read(key: _keyGeminiApiKey);

  /// Compatibility accessor: returns an empty string when no personal key is configured.
  Future<String> getGeminiApiKeyOrDefault() async {
    final userKey = await _storage.read(key: _keyGeminiApiKey);
    return userKey?.trim() ?? '';
  }

  Future<void> setGeminiApiKey(String key) => _storage.write(key: _keyGeminiApiKey, value: key);

  Future<void> deleteGeminiApiKey() => _storage.delete(key: _keyGeminiApiKey);

  /// Returns true if the user has configured a personal key.
  Future<bool> hasUserConfiguredKey() async {
    final userKey = await _storage.read(key: _keyGeminiApiKey);
    return userKey != null && userKey.isNotEmpty;
  }

  Future<bool> getMigrated() async => (await _storage.read(key: _keyMigrated)) == 'true';

  Future<void> setMigrated() => _storage.write(key: _keyMigrated, value: 'true');
}