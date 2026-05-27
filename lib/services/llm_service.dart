import 'dart:convert';
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../models/api_config.dart';
import '../models/comment_result.dart';
import '../models/expense_record.dart';
import '../models/history_analysis.dart';
import '../models/persona.dart';

class LlmService {
  final Dio _dio = Dio();

  Future<CommentResult> generateComment({
    required ApiConfig config,
    required ExpenseRecord expense,
    required Persona persona,
    required List<ExpenseRecord> history,
    required HistoryAnalysis analysis,
  }) async {
    try {
      final prompt = buildPrompt(expense, history, analysis);
      final response = await _callWithPersona(config, persona.prompt, prompt);
      return parseResponse(response);
    } catch (_) {
      return const CommentResult(
        comment: AppConstants.fallbackComment,
        emotion: EmotionTag.gentle,
      );
    }
  }

  String buildPrompt(
    ExpenseRecord expense,
    List<ExpenseRecord> history,
    HistoryAnalysis analysis,
  ) {
    final buffer = StringBuffer();

    // 当前消费信息
    buffer.writeln('【当前消费】');
    buffer.writeln('金额: ¥${expense.amount.toStringAsFixed(2)}');
    buffer.writeln('类别: ${expense.category.label}');
    if (expense.note.isNotEmpty) {
      buffer.writeln('备注: ${expense.note}');
    }
    buffer.writeln('时间: ${expense.formattedTime}');
    buffer.writeln();

    // 历史分析结果
    if (!analysis.skipped) {
      buffer.writeln('【历史分析】');

      if (analysis.overspending.isOver) {
        buffer.writeln(
          '⚠️ 超支警告: 本月该类别累计消费¥${analysis.overspending.currentTotal.toStringAsFixed(2)}，'
          '是历史月均¥${analysis.overspending.monthlyAverage.toStringAsFixed(2)}的'
          '${(analysis.overspending.ratio * 100).toStringAsFixed(0)}%！',
        );
      }

      if (analysis.repeatPattern.isRepeat) {
        buffer.writeln(
          '⚠️ 重复消费: ${analysis.repeatPattern.days}天内该类别已消费${analysis.repeatPattern.count}次！',
        );
      }

      if (analysis.sameCategory.isNotEmpty) {
        buffer.writeln('同类别最近记录:');
        for (final r in analysis.sameCategory.take(5)) {
          buffer.writeln('  - ¥${r.amount.toStringAsFixed(2)} ${r.note} (${r.formattedTime})');
        }
      }
      buffer.writeln();
    }

    // 正面关键词指令
    if (analysis.hasPositiveKeyword) {
      buffer.writeln('【特别指令】备注中包含正面情感关键词，请给予温柔肯定而非毒舌吐槽。');
      buffer.writeln();
    }

    // 必需品/非必需品分类指令
    buffer.writeln('【消费分类标准】');
    buffer.writeln('必需品类别（给予温柔肯定）: 餐饮(正餐)、交通(通勤)、医疗、教育');
    buffer.writeln('非必需品类别（给予毒舌评价）: 购物(奢侈品)、娱乐、频繁外卖、游戏充值');
    buffer.writeln();

    buffer.writeln('请根据以上信息，以你的人格风格给出评价。');
    buffer.writeln('必须返回JSON格式: {"comment": "评价文本(不超过200字)", "emotion": "情绪标签"}');
    buffer.writeln('emotion只能是: 愤怒、嘲讽、温柔、震惊');

    return buffer.toString();
  }

  CommentResult parseResponse(String raw) {
    try {
      // 尝试从响应中提取 JSON
      String jsonStr = raw.trim();

      // 如果响应包含 markdown 代码块，提取其中的 JSON
      final codeBlockMatch = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(jsonStr);
      if (codeBlockMatch != null) {
        jsonStr = codeBlockMatch.group(1)!.trim();
      }

      // 尝试找到 JSON 对象
      final jsonMatch = RegExp(r'\{[^}]*"comment"[^}]*\}').firstMatch(jsonStr);
      if (jsonMatch != null) {
        jsonStr = jsonMatch.group(0)!;
      }

      final map = jsonDecode(jsonStr) as Map<String, dynamic>;

      final comment = map['comment'] as String?;
      final emotionStr = map['emotion'] as String?;

      if (comment == null || comment.isEmpty) {
        return _fallback();
      }

      final validEmotions = ['愤怒', '嘲讽', '温柔', '震惊'];
      if (emotionStr == null || !validEmotions.contains(emotionStr)) {
        return _fallback();
      }

      final emotion = EmotionTag.fromString(emotionStr);
      final truncatedComment = comment.length > AppConstants.maxCommentLength
          ? comment.substring(0, AppConstants.maxCommentLength)
          : comment;

      return CommentResult(comment: truncatedComment, emotion: emotion);
    } catch (_) {
      return _fallback();
    }
  }

  CommentResult _fallback() {
    return const CommentResult(
      comment: AppConstants.fallbackComment,
      emotion: EmotionTag.gentle,
    );
  }

  Future<String> _callWithPersona(
    ApiConfig config,
    String systemPrompt,
    String userMessage,
  ) async {
    switch (config.provider) {
      case ApiProvider.claude:
        return _callClaudeWithPrompt(config, systemPrompt, userMessage);
      case ApiProvider.openai:
        return _callOpenAIWithPrompt(config, systemPrompt, userMessage);
      case ApiProvider.mimo:
      case ApiProvider.deepseek:
        return _callChatCompletionsWithPrompt(config, systemPrompt, userMessage);
    }
  }

  Future<CommentResult> generateCommentWithPersona({
    required ApiConfig config,
    required ExpenseRecord expense,
    required Persona persona,
    required List<ExpenseRecord> history,
    required HistoryAnalysis analysis,
  }) async {
    try {
      final systemPrompt = persona.prompt;
      final userMessage = buildPrompt(expense, history, analysis);
      final response = await _callWithPersona(config, systemPrompt, userMessage);
      return parseResponse(response);
    } catch (_) {
      return _fallback();
    }
  }

  Future<String> _callClaudeWithPrompt(
    ApiConfig config,
    String systemPrompt,
    String userMessage,
  ) async {
    final response = await _dio.post(
      config.provider.endpoint,
      options: Options(
        headers: {
          'x-api-key': config.apiKey,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
        },
        sendTimeout: AppConstants.llmTimeout,
        receiveTimeout: AppConstants.llmTimeout,
      ),
      data: {
        'model': config.provider.model,
        'max_tokens': 512,
        'system': systemPrompt,
        'messages': [
          {'role': 'user', 'content': userMessage},
        ],
      },
    );

    final data = response.data as Map<String, dynamic>;
    final content = data['content'] as List;
    return content.first['text'] as String;
  }

  Future<String> _callOpenAIWithPrompt(
    ApiConfig config,
    String systemPrompt,
    String userMessage,
  ) async {
    final response = await _dio.post(
      config.provider.endpoint,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${config.apiKey}',
          'content-type': 'application/json',
        },
        sendTimeout: AppConstants.llmTimeout,
        receiveTimeout: AppConstants.llmTimeout,
      ),
      data: {
        'model': config.provider.model,
        'input': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
      },
    );

    final data = response.data as Map<String, dynamic>;
    final output = data['output'] as List;
    for (final item in output) {
      if (item['type'] == 'message') {
        final content = item['content'] as List;
        for (final c in content) {
          if (c['type'] == 'output_text') {
            return c['text'] as String;
          }
        }
      }
    }
    throw Exception('Unexpected OpenAI response format');
  }

  Future<String> _callChatCompletionsWithPrompt(
    ApiConfig config,
    String systemPrompt,
    String userMessage,
  ) async {
    final response = await _dio.post(
      config.provider.endpoint,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${config.apiKey}',
          'content-type': 'application/json',
        },
        sendTimeout: AppConstants.llmTimeout,
        receiveTimeout: AppConstants.llmTimeout,
      ),
      data: {
        'model': config.provider.model,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
        'max_tokens': 512,
      },
    );

    final data = response.data as Map<String, dynamic>;
    final choices = data['choices'] as List;
    return choices.first['message']['content'] as String;
  }

  Future<({bool ok, String? error})> testApiKey(ApiConfig config) async {
    try {
      final testMessage = '请回复"OK"两个字母，不要回复其他内容。';

      switch (config.provider) {
        case ApiProvider.claude:
          await _dio.post(
            config.provider.endpoint,
            options: Options(
              headers: {
                'x-api-key': config.apiKey,
                'anthropic-version': '2023-06-01',
                'content-type': 'application/json',
              },
              sendTimeout: AppConstants.testApiTimeout,
              receiveTimeout: AppConstants.testApiTimeout,
            ),
            data: {
              'model': config.provider.model,
              'max_tokens': 10,
              'messages': [
                {'role': 'user', 'content': testMessage},
              ],
            },
          );
          break;
        case ApiProvider.openai:
          await _dio.post(
            config.provider.endpoint,
            options: Options(
              headers: {
                'Authorization': 'Bearer ${config.apiKey}',
                'content-type': 'application/json',
              },
              sendTimeout: AppConstants.testApiTimeout,
              receiveTimeout: AppConstants.testApiTimeout,
            ),
            data: {
              'model': config.provider.model,
              'input': testMessage,
            },
          );
          break;
        case ApiProvider.mimo:
        case ApiProvider.deepseek:
          await _dio.post(
            config.provider.endpoint,
            options: Options(
              headers: {
                'Authorization': 'Bearer ${config.apiKey}',
                'content-type': 'application/json',
              },
              sendTimeout: AppConstants.testApiTimeout,
              receiveTimeout: AppConstants.testApiTimeout,
            ),
            data: {
              'model': config.provider.model,
              'messages': [
                {'role': 'user', 'content': testMessage},
              ],
              'max_tokens': 10,
            },
          );
          break;
      }

      return (ok: true, error: null);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return (ok: false, error: '请求超时，请检查网络连接');
      }
      if (e.response?.statusCode == 401) {
        return (ok: false, error: 'API 密钥无效');
      }
      if (e.response?.statusCode == 403) {
        return (ok: false, error: 'API 密钥权限不足');
      }
      return (ok: false, error: '验证失败: ${e.message}');
    } catch (e) {
      return (ok: false, error: '验证失败: $e');
    }
  }
}
