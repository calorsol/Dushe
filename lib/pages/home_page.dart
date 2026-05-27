import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../constants/theme.dart';
import '../models/expense_record.dart';
import '../providers/api_config_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/persona_provider.dart';
import '../services/history_analyzer.dart';
import '../services/llm_service.dart';
import '../widgets/anim_modal.dart';
import '../widgets/expense_form.dart';
import '../widgets/persona_bar.dart';
import 'main_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _llmService = LlmService();
  final _historyAnalyzer = HistoryAnalyzer();
  final _uuid = const Uuid();

  @override
  Widget build(BuildContext context) {
    final isGenerating = ref.watch(isGeneratingProvider);
    final apiConfig = ref.watch(apiConfigProvider).valueOrNull;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 品牌标题
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: AppTheme.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryOrange.withOpacity(0.42),
                        blurRadius: 26,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      '赛',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FINANCIAL VERDICT CENTER',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '赛博老妈',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // API 未配置提示
            if (apiConfig == null || !apiConfig.isConfigured)
              _buildApiNotice(context),

            // 人格切换栏
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.panelColor.withOpacity(0.86),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: const PersonaBar(),
            ),
            const SizedBox(height: 18),

            // 消费输入表单
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.panelColor.withOpacity(0.86),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: ExpenseForm(
                isLoading: isGenerating,
                onSubmit: _handleSubmit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApiNotice(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.primaryPink.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppTheme.primaryPink.withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              '尚未配置 API 密钥，请前往设置页面配置后使用',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFFFFD5DA),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              // 切换到设置页（index 2）
              ref.read(navIndexProvider.notifier).state = 2;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryPink,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '去配置',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSubmit(
    double amount,
    ExpenseCategory category,
    String note,
  ) async {
    final apiConfig = ref.read(apiConfigProvider).valueOrNull;
    if (apiConfig == null || !apiConfig.isConfigured) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先配置 API 密钥')),
        );
      }
      return;
    }

    // 创建消费记录
    final record = ExpenseRecord(
      id: _uuid.v4(),
      amount: amount,
      category: category,
      note: note,
      timestamp: DateTime.now(),
    );

    // 保存到数据库
    await ref.read(expenseListProvider.notifier).addExpense(record);

    // 开始生成评价
    ref.read(isGeneratingProvider.notifier).state = true;

    try {
      // 获取历史记录
      final store = ref.read(expenseStoreProvider);
      final history =
          await store.getRecentExpenses(AppConstants.historyContextCount);
      final allHistory = await store.getAllExpenses();

      // 分析历史
      final analysis = _historyAnalyzer.analyze(record, allHistory);

      // 获取当前人格
      final persona = ref.read(currentPersonaProvider).valueOrNull ??
          (await ref.read(personaManagerProvider).getCurrentPersona());

      // 调用 LLM
      final result = await _llmService.generateCommentWithPersona(
        config: apiConfig,
        expense: record,
        persona: persona,
        history: history,
        analysis: analysis,
      );

      // 更新记录
      await ref.read(expenseListProvider.notifier).updateExpenseComment(
            record.id,
            result.comment,
            result.emotion,
          );

      // 显示动画弹窗
      if (mounted) {
        await AnimModal.show(
          context,
          comment: result.comment,
          emotion: result.emotion,
        );
      }
    } finally {
      ref.read(isGeneratingProvider.notifier).state = false;
    }
  }
}
