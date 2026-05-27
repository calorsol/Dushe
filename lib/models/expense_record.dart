import 'package:intl/intl.dart';

enum ExpenseCategory {
  dining('餐饮'),
  shopping('购物'),
  transport('交通'),
  entertainment('娱乐'),
  housing('居住'),
  medical('医疗'),
  education('教育'),
  social('人情'),
  other('其他');

  final String label;
  const ExpenseCategory(this.label);

  static ExpenseCategory fromString(String value) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}

enum EmotionTag {
  angry('愤怒'),
  sarcastic('嘲讽'),
  gentle('温柔'),
  shocked('震惊');

  final String label;
  const EmotionTag(this.label);

  static EmotionTag fromString(String value) {
    return EmotionTag.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => EmotionTag.gentle,
    );
  }
}

class ExpenseRecord {
  final String id;
  final double amount;
  final ExpenseCategory category;
  final String note;
  final DateTime timestamp;
  final String comment;
  final EmotionTag emotion;

  const ExpenseRecord({
    required this.id,
    required this.amount,
    required this.category,
    this.note = '',
    required this.timestamp,
    this.comment = '',
    this.emotion = EmotionTag.gentle,
  });

  ExpenseRecord copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    String? note,
    DateTime? timestamp,
    String? comment,
    EmotionTag? emotion,
  }) {
    return ExpenseRecord(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
      comment: comment ?? this.comment,
      emotion: emotion ?? this.emotion,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category.name,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
      'comment': comment,
      'emotion': emotion.name,
    };
  }

  factory ExpenseRecord.fromMap(Map<String, dynamic> map) {
    return ExpenseRecord(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.fromString(map['category'] as String),
      note: map['note'] as String? ?? '',
      timestamp: DateTime.parse(map['timestamp'] as String),
      comment: map['comment'] as String? ?? '',
      emotion: EmotionTag.fromString(map['emotion'] as String? ?? 'gentle'),
    );
  }

  String get formattedTime => DateFormat('yyyy-MM-dd HH:mm').format(timestamp);
  String get formattedAmount => '¥${amount.toStringAsFixed(2)}';
}
