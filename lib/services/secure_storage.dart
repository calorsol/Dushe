import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/api_config.dart';

class SecureStorageService {
  static const _keyApiKey = 'api_key';
  static const _keyProvider = 'api_provider';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveApiConfig(ApiConfig config) async {
    await _storage.write(key: _keyApiKey, value: config.apiKey);
    await _storage.write(key: _keyProvider, value: config.provider.name);
  }

  Future<ApiConfig?> getApiConfig() async {
    final apiKey = await _storage.read(key: _keyApiKey);
    final providerStr = await _storage.read(key: _keyProvider);

    if (apiKey == null || apiKey.trim().isEmpty) return null;

    final provider = providerStr != null
        ? ApiProvider.fromString(providerStr)
        : ApiProvider.deepseek;

    return ApiConfig(provider: provider, apiKey: apiKey);
  }

  Future<void> clearApiConfig() async {
    await _storage.delete(key: _keyApiKey);
    await _storage.delete(key: _keyProvider);
  }
}
