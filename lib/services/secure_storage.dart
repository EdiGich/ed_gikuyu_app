import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Personal keys only. Never install a dummy key or include keys in backups.
class SecureStorage {
  static const _keyGeminiApiKey = 'gemini_api_key';
  static const _keyMigrated = 'gemini_migrated';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static String? usableKey(String? value) {
    final key = value?.trim();
    return key == null || key.isEmpty || key == 'DEFAULT_API_KEY_PLACEHOLDER' ? null : key;
  }
  Future<String?> getGeminiApiKey() async => usableKey(await _storage.read(key: _keyGeminiApiKey));
  Future<String> getGeminiApiKeyOrDefault() async => await getGeminiApiKey() ?? '';
  Future<void> setGeminiApiKey(String value) async {
    final key=usableKey(value);
    if(key==null) throw ArgumentError('Enter a personal API key');
    await _storage.write(key:_keyGeminiApiKey,value:key);
  }
  Future<void> deleteGeminiApiKey() => _storage.delete(key: _keyGeminiApiKey);
  Future<String?> getOpenAIApiKey() async => usableKey(await _storage.read(key:'openai_api_key'));
  Future<void> setOpenAIApiKey(String value) async {
    final key=usableKey(value);
    if(key==null) throw ArgumentError('Enter a personal API key');
    await _storage.write(key:'openai_api_key',value:key);
  }
  Future<void> deleteOpenAIApiKey() => _storage.delete(key:'openai_api_key');
  Future<bool> hasUserConfiguredKey() async => await getGeminiApiKey() != null;
  Future<void> initializeDefaultKeyIfNeeded() async {
    if(await _storage.read(key:_keyGeminiApiKey)=='DEFAULT_API_KEY_PLACEHOLDER') await deleteGeminiApiKey();
  }
  Future<bool> getMigrated() async => (await _storage.read(key: _keyMigrated)) == 'true';
  Future<void> setMigrated() => _storage.write(key: _keyMigrated, value: 'true');
}
