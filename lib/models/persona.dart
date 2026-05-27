/// 统一的人格模型，兼容内置和自定义人格
class Persona {
  final String id;
  final String name;
  final String icon;
  final String prompt;
  final bool isBuiltIn;
  final DateTime? createdAt;

  const Persona({
    required this.id,
    required this.name,
    required this.icon,
    required this.prompt,
    this.isBuiltIn = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'prompt': prompt,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory Persona.fromMap(Map<String, dynamic> map) {
    return Persona(
      id: map['id'] as String,
      name: map['name'] as String,
      icon: map['icon'] as String,
      prompt: map['prompt'] as String,
      isBuiltIn: false,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
    );
  }

  Persona copyWith({
    String? name,
    String? icon,
    String? prompt,
  }) {
    return Persona(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      prompt: prompt ?? this.prompt,
      isBuiltIn: isBuiltIn,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Persona && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
