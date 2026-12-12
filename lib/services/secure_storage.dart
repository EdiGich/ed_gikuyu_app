import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _keyGeminiApiKey = 'gemini_api_key';
  static const _keyMigrated = 'gemini_migrated';
  static const _keyDefaultKeyInitialized = 'gemini_default_key_initialized';

  // Default API key placeholder - actual key loaded from secure storage or environment
  // The actual key should be configured via --dart-define=GEMINI_API_KEY at build time
  // or entered by the user in the Settings screen
  static const _defaultGeminiApiKey = 'DEFAULT_API_KEY_PLACEHOLDER';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getGeminiApiKey() => _storage.read(key: _keyGeminiApiKey);

  /// Compatibility accessor: returns the user's key if set, otherwise empty string.
  /// The default key is handled at the provider level.
  Future<String> getGeminiApiKeyOrDefault() async {
    final userKey = await _storage.read(key: _keyGeminiApiKey);
    return userKey?.trim() ?? '';
  }

  Future<void> setGeminiApiKey(String key) => _storage.write(key: _keyGeminiApiKey, value: key);

  Future<void> deleteGeminiApiKey() => _storage.delete(key: _keyGeminiApiKey);

  /// Returns true if the user has explicitly configured a personal key.
  Future<bool> hasUserConfiguredKey() async {
    final userKey = await _storage.read(key: _keyGeminiApiKey);
    return userKey != null && userKey.isNotEmpty;
  }

  /// Initialize the default API key on first app launch if no user key exists.
  Future<void> initializeDefaultKeyIfNeeded() async {
    final initialized = await _storage.read(key: _keyDefaultKeyInitialized);
    if (initialized == 'true') return;

    final userKey = await _storage.read(key: _keyGeminiApiKey);
    if (userKey == null || userKey.isEmpty) {
      await _storage.write(key: _keyGeminiApiKey, value: _defaultGeminiApiKey);
    }
    await _storage.write(key: _keyDefaultKeyInitialized, value: 'true');
  }

  Future<bool> getMigrated() async => (await _storage.read(key: _keyMigrated)) == 'true';

  Future<void> setMigrated() => _storage.write(key: _keyMigrated, value: 'true');
}