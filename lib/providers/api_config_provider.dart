import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/api_config.dart';
import '../services/secure_storage.dart';

final secureStorageProvider =
    Provider<SecureStorageService>((ref) => SecureStorageService());

final apiConfigProvider =
    AsyncNotifierProvider<ApiConfigNotifier, ApiConfig?>(ApiConfigNotifier.new);

class ApiConfigNotifier extends AsyncNotifier<ApiConfig?> {
  @override
  Future<ApiConfig?> build() async {
    final storage = ref.read(secureStorageProvider);
    return storage.getApiConfig();
  }

  Future<void> saveConfig(ApiConfig config) async {
    final storage = ref.read(secureStorageProvider);
    await storage.saveApiConfig(config);
    state = AsyncData(config);
  }

  Future<void> clearConfig() async {
    final storage = ref.read(secureStorageProvider);
    await storage.clearApiConfig();
    state = const AsyncData(null);
  }
}
