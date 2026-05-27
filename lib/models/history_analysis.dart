import 'expense_record.dart';

class OverspendingResult {
  final bool isOver;
  final double ratio;
  final double monthlyAverage;
  final double currentTotal;

  const OverspendingResult({
    required this.isOver,
    required this.ratio,
    required this.monthlyAverage,
    required this.currentTotal,
  });

  static const none = OverspendingResult(
    isOver: false,
    ratio: 0,
    monthlyAverage: 0,
    currentTotal: 0,
  );
}

class RepeatPatternResult {
  final bool isRepeat;
  final int count;
  final int days;

  const RepeatPatternResult({
    required this.isRepeat,
    required this.count,
    required this.days,
  });

  static const none = RepeatPatternResult(
    isRepeat: false,
    count: 0,
    days: 7,
  );
}

class HistoryAnalysis {
  final bool skipped;
  final List<ExpenseRecord> sameCategory;
  final OverspendingResult overspending;
  final RepeatPatternResult repeatPattern;
  final bool hasPositiveKeyword;

  const HistoryAnalysis({
    required this.skipped,
    required this.sameCategory,
    required this.overspending,
    required this.repeatPattern,
    required this.hasPositiveKeyword,
  });

  static const empty = HistoryAnalysis(
    skipped: true,
    sameCategory: [],
    overspending: OverspendingResult.none,
    repeatPattern: RepeatPatternResult.none,
    hasPositiveKeyword: false,
  );
}
