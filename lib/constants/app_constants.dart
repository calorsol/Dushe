class AppConstants {
  AppConstants._();

  // 金额限制
  static const double minAmount = 0.01;
  static const double maxAmount = 999999.99;

  // 备注限制
  static const int maxNoteLength = 50;

  // API 密钥限制
  static const int maxApiKeyLength = 256;

  // LLM 超时
  static const Duration llmTimeout = Duration(seconds: 15);
  static const Duration testApiTimeout = Duration(seconds: 10);

  // 历史记录
  static const int historyContextCount = 20;
  static const int sameCategoryLimit = 10;
  static const int pageSize = 50;
  static const int minHistoryForAnalysis = 5;
  static const int minSameCategoryForAnalysis = 2;

  // 超支检测
  static const double overspendingThreshold = 1.5; // 150%
  static const int minMonthsForAverage = 2;

  // 重复消费检测
  static const int repeatDays = 7;
  static const int repeatMinCount = 3;

  // 正面关键词
  static const List<String> positiveKeywords = [
    '妈妈', '爸爸', '生日', '礼物', '纪念日', '慈善', '捐',
  ];

  // 兜底评价
  static const String fallbackComment = '嗯...这笔消费我暂时不评价，你自己心里有数就好。';

  // 评价最大长度
  static const int maxCommentLength = 200;

  // 动画时长
  static const Duration animEntryMin = Duration(milliseconds: 500);
  static const Duration animEntryMax = Duration(milliseconds: 1000);
  static const Duration animEntry = Duration(milliseconds: 700);
  static const Duration animExit = Duration(milliseconds: 250);
  static const Duration personaSwitchDuration = Duration(milliseconds: 200);
}
