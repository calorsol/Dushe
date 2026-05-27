import 'package:shared_preferences/shared_preferences.dart';
import '../constants/persona_prompts.dart';
import '../models/persona.dart';
import 'expense_store.dart';

class PersonaManager {
  static const _currentKey = 'current_persona_id';

  final ExpenseStore _store;

  PersonaManager(this._store);

  /// 获取所有人格（内置 + 自定义）
  Future<List<Persona>> getAllPersonas() async {
    final builtIn = PersonaPrompts.getBuiltInPersonas();
    final custom = await _store.getCustomPersonas();
    return [...builtIn, ...custom];
  }

  /// 获取当前选中的人格
  Future<Persona> getCurrentPersona() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_currentKey);

    if (id == null) {
      return PersonaType.angryMom.toPersona();
    }

    final all = await getAllPersonas();
    return all.firstWhere(
      (p) => p.id == id,
      orElse: () => PersonaType.angryMom.toPersona(),
    );
  }

  /// 设置当前选中的人格
  Future<void> setCurrentPersona(String personaId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentKey, personaId);
  }

  /// 添加自定义人格
  Future<void> addCustomPersona(Persona persona) async {
    await _store.saveCustomPersona(persona);
  }

  /// 更新自定义人格
  Future<void> updateCustomPersona(Persona persona) async {
    await _store.updateCustomPersona(persona);
  }

  /// 删除自定义人格
  Future<void> deleteCustomPersona(String id) async {
    await _store.deleteCustomPersona(id);

    // 如果删除的是当前选中的，切回默认
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString(_currentKey);
    if (currentId == id) {
      await prefs.setString(_currentKey, 'builtin_angryMom');
    }
  }
}
