import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/theme.dart';
import '../models/persona.dart';
import '../providers/persona_provider.dart';
import 'persona_editor_dialog.dart';

class PersonaBar extends ConsumerWidget {
  const PersonaBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personaListAsync = ref.watch(personaListProvider);
    final currentAsync = ref.watch(currentPersonaProvider);
    final currentPersona = currentAsync.valueOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题区域
        Row(
          children: [
            // 当前人格大图标
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: AppTheme.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPink.withOpacity(0.35),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  currentPersona?.icon ?? '妈',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVE JUDGE',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  currentPersona?.name ?? '暴躁老妈',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 人格选项（Wrap 流式布局）
        personaListAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (personas) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // 所有人格按钮
              ...personas.map((persona) {
                final isSelected = persona.id == currentPersona?.id;
                return _PersonaOption(
                  persona: persona,
                  isSelected: isSelected,
                  onTap: () {
                    ref
                        .read(currentPersonaProvider.notifier)
                        .setPersona(persona);
                  },
                  onLongPress: persona.isBuiltIn
                      ? null
                      : () => _showCustomPersonaMenu(context, ref, persona),
                );
              }),
              // "+" 添加按钮
              _AddPersonaButton(
                onTap: () => _showAddDialog(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) async {
    final persona = await PersonaEditorDialog.show(context);
    if (persona != null) {
      await ref.read(personaListProvider.notifier).addPersona(persona);
      ref.read(currentPersonaProvider.notifier).setPersona(persona);
    }
  }

  void _showCustomPersonaMenu(
      BuildContext context, WidgetRef ref, Persona persona) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.panelColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      persona.icon,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      persona.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: AppTheme.borderColor),
              // 编辑
              ListTile(
                leading: const Icon(Icons.edit_rounded,
                    color: AppTheme.textSecondary),
                title: const Text('编辑角色',
                    style: TextStyle(color: AppTheme.textPrimary)),
                onTap: () async {
                  Navigator.pop(ctx);
                  final edited =
                      await PersonaEditorDialog.show(context, persona: persona);
                  if (edited != null) {
                    await ref
                        .read(personaListProvider.notifier)
                        .updatePersona(edited);
                    // 如果编辑的是当前选中的，刷新
                    final current =
                        ref.read(currentPersonaProvider).valueOrNull;
                    if (current?.id == edited.id) {
                      ref
                          .read(currentPersonaProvider.notifier)
                          .setPersona(edited);
                    }
                  }
                },
              ),
              // 删除
              ListTile(
                leading:
                    const Icon(Icons.delete_rounded, color: AppTheme.primaryPink),
                title: const Text('删除角色',
                    style: TextStyle(color: AppTheme.primaryPink)),
                onTap: () async {
                  Navigator.pop(ctx);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      backgroundColor: AppTheme.panelColor,
                      title: const Text('确认删除',
                          style: TextStyle(color: AppTheme.textPrimary)),
                      content: Text('确定要删除「${persona.name}」吗？',
                          style:
                              const TextStyle(color: AppTheme.textSecondary)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('取消'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('删除',
                              style: TextStyle(color: AppTheme.primaryPink)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref
                        .read(personaListProvider.notifier)
                        .deletePersona(persona.id);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonaOption extends StatelessWidget {
  final Persona persona;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _PersonaOption({
    required this.persona,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 62,
        height: 52,
        decoration: BoxDecoration(
          color: AppTheme.panelColorLight.withOpacity(0.78),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryOrange.withOpacity(0.62)
                : Colors.transparent,
          ),
          gradient: isSelected ? AppTheme.selectedGradient : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: Colors.white.withOpacity(0.06),
              ),
              child: Center(
                child: Text(
                  persona.icon,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              persona.name.length > 2
                  ? persona.name.substring(0, 2)
                  : persona.name,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPersonaButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddPersonaButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.primaryPink.withOpacity(0.4),
            style: BorderStyle.solid,
          ),
          color: AppTheme.primaryPink.withOpacity(0.08),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 20, color: AppTheme.primaryPink),
            SizedBox(height: 2),
            Text(
              '自定义',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryPink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
