import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../constants/theme.dart';
import '../models/api_config.dart';
import '../providers/api_config_provider.dart';
import '../services/llm_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _apiKeyController = TextEditingController();
  ApiProvider _selectedProvider = ApiProvider.deepseek;
  bool _isTesting = false;
  String? _testResult;
  bool? _testSuccess;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final config = ref.read(apiConfigProvider).valueOrNull;
    if (config != null) {
      setState(() {
        _selectedProvider = config.provider;
        _apiKeyController.text = config.apiKey;
      });
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() {
        _testResult = 'API 密钥不能为空';
        _testSuccess = false;
      });
      return;
    }

    final config = ApiConfig(provider: _selectedProvider, apiKey: apiKey);

    setState(() {
      _isTesting = true;
      _testResult = null;
      _testSuccess = null;
    });

    final llmService = LlmService();
    final result = await llmService.testApiKey(config);

    setState(() {
      _isTesting = false;
      _testSuccess = result.ok;
      _testResult = result.ok ? '验证成功！密钥有效' : result.error ?? '验证失败';
    });

    if (result.ok) {
      await ref.read(apiConfigProvider.notifier).saveConfig(config);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentConfig = ref.watch(apiConfigProvider).valueOrNull;
    final isConfigured = currentConfig != null && currentConfig.isConfigured;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SETTINGS',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              '系统配置',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // 配置状态
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: isConfigured
                    ? const Color(0x1F34D399)
                    : AppTheme.primaryPink.withOpacity(0.12),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isConfigured
                      ? const Color(0x5534D399)
                      : AppTheme.primaryPink.withOpacity(0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isConfigured ? Icons.check_circle : Icons.warning_rounded,
                    size: 18,
                    color: isConfigured
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFFFDA4AF),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isConfigured
                        ? '已配置 - ${currentConfig.provider.label}'
                        : '未配置 API 密钥',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isConfigured
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFFFDA4AF),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // API 提供商选择
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.panelColor.withOpacity(0.86),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API PROVIDER',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 12),
                  ...ApiProvider.values.map((provider) {
                    final isSelected = _selectedProvider == provider;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedProvider = provider),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color:
                                AppTheme.panelColorLight.withOpacity(0.78),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryOrange.withOpacity(0.62)
                                  : Colors.transparent,
                            ),
                            gradient:
                                isSelected ? AppTheme.selectedGradient : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.primaryOrange
                                        : AppTheme.textSecondary,
                                    width: 2,
                                  ),
                                  color: isSelected
                                      ? AppTheme.primaryOrange
                                      : Colors.transparent,
                                ),
                                child: isSelected
                                    ? const Icon(Icons.check,
                                        size: 12, color: Colors.white)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                provider.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppTheme.textPrimary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // API 密钥输入
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.panelColor.withOpacity(0.86),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API KEY',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: true,
                    maxLength: AppConstants.maxApiKeyLength,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: '输入你的 API 密钥',
                      counterStyle:
                          TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 测试结果
                  if (_testResult != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: _testSuccess == true
                            ? const Color(0x1F34D399)
                            : AppTheme.primaryPink.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _testResult!,
                        style: TextStyle(
                          fontSize: 13,
                          color: _testSuccess == true
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFFFECDD3),
                        ),
                      ),
                    ),

                  // 保存按钮
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient:
                            _isTesting ? null : AppTheme.primaryGradient,
                        color: _isTesting
                            ? Colors.grey.withOpacity(0.3)
                            : null,
                      ),
                      child: MaterialButton(
                        onPressed: _isTesting ? null : _saveAndTest,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          _isTesting ? '验证中...' : '保存并验证',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _isTesting
                                ? AppTheme.textSecondary
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
