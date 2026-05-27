enum ApiProvider {
  claude('Claude API', 'https://api.anthropic.com/v1/messages', 'claude-sonnet-4-20250514'),
  openai('OpenAI API', 'https://api.openai.com/v1/responses', 'gpt-4.1-mini'),
  mimo('Mimo API', 'https://api.xiaomimimo.com/v1/chat/completions', 'mimo-v2-flash'),
  deepseek('DeepSeek API', 'https://api.deepseek.com/chat/completions', 'deepseek-v4-flash');

  final String label;
  final String endpoint;
  final String model;
  const ApiProvider(this.label, this.endpoint, this.model);

  static ApiProvider fromString(String value) {
    return ApiProvider.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ApiProvider.deepseek,
    );
  }
}

class ApiConfig {
  final ApiProvider provider;
  final String apiKey;

  const ApiConfig({
    required this.provider,
    required this.apiKey,
  });

  bool get isConfigured => apiKey.trim().isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'provider': provider.name,
      'apiKey': apiKey,
    };
  }

  factory ApiConfig.fromMap(Map<String, dynamic> map) {
    return ApiConfig(
      provider: ApiProvider.fromString(map['provider'] as String),
      apiKey: map['apiKey'] as String,
    );
  }
}
