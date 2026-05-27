import '../constants/app_constants.dart';
import '../models/expense_record.dart';
import '../models/history_analysis.dart';

class HistoryAnalyzer {
  HistoryAnalysis analyze(ExpenseRecord current, List<ExpenseRecord> history) {
    // 历史记录不足时跳过分析
    if (history.length < AppConstants.minHistoryForAnalysis) {
      return HistoryAnalysis(
        skipped: true,
        sameCategory: [],
        overspending: OverspendingResult.none,
        repeatPattern: RepeatPatternResult.none,
        hasPositiveKeyword: hasPositiveKeywords(current.note),
      );
    }

    final sameCategory = getSameCategoryRecords(current, history);

    // 同类别记录不足时跳过历史关联分析
    if (sameCategory.length < AppConstants.minSameCategoryForAnalysis) {
      return HistoryAnalysis(
        skipped: true,
        sameCategory: sameCategory,
        overspending: OverspendingResult.none,
        repeatPattern: RepeatPatternResult.none,
        hasPositiveKeyword: hasPositiveKeywords(current.note),
      );
    }

    return HistoryAnalysis(
      skipped: false,
      sameCategory: sameCategory,
      overspending: detectOverspending(current, history),
      repeatPattern: detectRepeatPattern(current, sameCategory),
      hasPositiveKeyword: hasPositiveKeywords(current.note),
    );
  }

  List<ExpenseRecord> getSameCategoryRecords(
    ExpenseRecord current,
    List<ExpenseRecord> history, {
    int limit = AppConstants.sameCategoryLimit,
  }) {
    return history
        .where((r) => r.category == current.category)
        .take(limit)
        .toList();
  }

  OverspendingResult detectOverspending(
    ExpenseRecord current,
    List<ExpenseRecord> allHistory,
  ) {
    final now = current.timestamp;
    final currentMonthStart = DateTime(now.year, now.month, 1);

    // 获取同类别的所有历史记录（不含当月）
    final sameCategoryHistory = allHistory
        .where((r) =>
            r.category == current.category &&
            r.timestamp.isBefore(currentMonthStart))
        .toList();

    if (sameCategoryHistory.isEmpty) return OverspendingResult.none;

    // 计算历史月份跨度
    final months = _getDistinctMonths(sameCategoryHistory);
    if (months.length < AppConstants.minMonthsForAverage) {
      return OverspendingResult.none;
    }

    // 计算历史月均
    final totalHistorical =
        sameCategoryHistory.fold<double>(0, (sum, r) => sum + r.amount);
    final monthlyAverage = totalHistorical / months.length;

    // 计算当月同类别累计（含当前这笔）
    final currentMonthTotal = allHistory
            .where((r) =>
                r.category == current.category &&
                !r.timestamp.isBefore(currentMonthStart))
            .fold<double>(0, (sum, r) => sum + r.amount) +
        current.amount;

    final ratio =
        monthlyAverage > 0 ? currentMonthTotal / monthlyAverage : 0.0;

    return OverspendingResult(
      isOver: ratio >= AppConstants.overspendingThreshold,
      ratio: ratio,
      monthlyAverage: monthlyAverage,
      currentTotal: currentMonthTotal,
    );
  }

  RepeatPatternResult detectRepeatPattern(
    ExpenseRecord current,
    List<ExpenseRecord> sameCategory,
  ) {
    final cutoff = current.timestamp.subtract(
      const Duration(days: AppConstants.repeatDays),
    );

    final recentSame = sameCategory
        .where((r) => r.timestamp.isAfter(cutoff))
        .toList();

    // 加上当前这笔
    final count = recentSame.length + 1;

    return RepeatPatternResult(
      isRepeat: count >= AppConstants.repeatMinCount,
      count: count,
      days: AppConstants.repeatDays,
    );
  }

  bool hasPositiveKeywords(String note) {
    if (note.isEmpty) return false;
    return AppConstants.positiveKeywords.any((kw) => note.contains(kw));
  }

  Set<String> _getDistinctMonths(List<ExpenseRecord> records) {
    return records
        .map((r) => '${r.timestamp.year}-${r.timestamp.month}')
        .toSet();
  }
}
