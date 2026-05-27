import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/theme.dart';
import '../models/expense_record.dart';
import '../providers/expense_provider.dart';
import '../widgets/anim_modal.dart';
import '../widgets/stats_card.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expenseListProvider);

    return SafeArea(
      child: expensesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryPink),
        ),
        error: (e, _) => Center(
          child: Text('加载失败: $e',
              style: const TextStyle(color: AppTheme.textSecondary)),
        ),
        data: (expenses) {
          if (expenses.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildContent(context, ref, expenses);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '📝',
            style: TextStyle(fontSize: 48, color: AppTheme.textSecondary.withOpacity(0.5)),
          ),
          const SizedBox(height: 16),
          const Text(
            '还没有消费记录',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '去记一笔账，接受审判吧！',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<ExpenseRecord> expenses,
  ) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXPENSE HISTORY',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 4),
                const Text(
                  '消费审判记录',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                StatsCard(expenses: expenses),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= expenses.length) return null;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _HistoryItem(
                    record: expenses[index],
                    onTap: () {
                      if (expenses[index].comment.isNotEmpty) {
                        AnimModal.show(
                          context,
                          comment: expenses[index].comment,
                          emotion: expenses[index].emotion,
                        );
                      }
                    },
                  ),
                );
              },
              childCount: expenses.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final ExpenseRecord record;
  final VoidCallback onTap;

  const _HistoryItem({required this.record, required this.onTap});

  Color get _emotionColor => switch (record.emotion) {
        EmotionTag.angry => AppTheme.angryColor,
        EmotionTag.sarcastic => AppTheme.sarcasticColor,
        EmotionTag.gentle => AppTheme.gentleColor,
        EmotionTag.shocked => AppTheme.shockedColor,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        constraints: const BoxConstraints(minHeight: 82),
        decoration: BoxDecoration(
          color: AppTheme.panelColor.withOpacity(0.86),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 第一行：金额 + 类别 + 时间
            Row(
              children: [
                Text(
                  record.formattedAmount,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: AppTheme.primaryPink.withOpacity(0.12),
                  ),
                  child: Text(
                    record.category.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryPink,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  record.formattedTime,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            // 备注
            if (record.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                record.note,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            // 评价
            if (record.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: _emotionColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      record.comment,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textPrimary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: _emotionColor.withOpacity(0.12),
                    ),
                    child: Text(
                      record.emotion.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _emotionColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
