import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/persona.dart';
import '../providers/expense_provider.dart';
import '../services/persona_manager.dart';

final personaManagerProvider = Provider<PersonaManager>((ref) {
  final store = ref.read(expenseStoreProvider);
  return PersonaManager(store);
});

/// 所有人格列表（内置 + 自定义）
final personaListProvider =
    AsyncNotifierProvider<PersonaListNotifier, List<Persona>>(
  PersonaListNotifier.new,
);

class PersonaListNotifier extends AsyncNotifier<List<Persona>> {
  @override
  Future<List<Persona>> build() async {
    final manager = ref.read(personaManagerProvider);
    return manager.getAllPersonas();
  }

  Future<void> addPersona(Persona persona) async {
    final manager = ref.read(personaManagerProvider);
    await manager.addCustomPersona(persona);
    state = AsyncData(await manager.getAllPersonas());
  }

  Future<void> updatePersona(Persona persona) async {
    final manager = ref.read(personaManagerProvider);
    await manager.updateCustomPersona(persona);
    state = AsyncData(await manager.getAllPersonas());
  }

  Future<void> deletePersona(String id) async {
    final manager = ref.read(personaManagerProvider);
    await manager.deleteCustomPersona(id);
    state = AsyncData(await manager.getAllPersonas());
    // 如果删除的是当前选中的，刷新当前人格
    ref.invalidate(currentPersonaProvider);
  }
}

/// 当前选中的人格
final currentPersonaProvider =
    AsyncNotifierProvider<CurrentPersonaNotifier, Persona>(
  CurrentPersonaNotifier.new,
);

class CurrentPersonaNotifier extends AsyncNotifier<Persona> {
  @override
  Future<Persona> build() async {
    final manager = ref.read(personaManagerProvider);
    return manager.getCurrentPersona();
  }

  Future<void> setPersona(Persona persona) async {
    final manager = ref.read(personaManagerProvider);
    await manager.setCurrentPersona(persona.id);
    state = AsyncData(persona);
  }
}
