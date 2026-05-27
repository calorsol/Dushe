import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../constants/theme.dart';
import '../models/persona.dart';

class PersonaEditorDialog extends StatefulWidget {
  /// 如果传入 persona，则为编辑模式；否则为新建模式
  final Persona? persona;

  const PersonaEditorDialog({super.key, this.persona});

  /// 显示弹窗，返回创建/编辑后的 Persona，取消返回 null
  static Future<Persona?> show(BuildContext context, {Persona? persona}) {
    return showDialog<Persona>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PersonaEditorDialog(persona: persona),
    );
  }

  @override
  State<PersonaEditorDialog> createState() => _PersonaEditorDialogState();
}

class _PersonaEditorDialogState extends State<PersonaEditorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _iconController;
  late final TextEditingController _promptController;
  String? _errorMessage;

  bool get isEditing => widget.persona != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.persona?.name ?? '');
    _iconController = TextEditingController(text: widget.persona?.icon ?? '');
    _promptController =
        TextEditingController(text: widget.persona?.prompt ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _iconController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _errorMessage = null);

    final name = _nameController.text.trim();
    final icon = _iconController.text.trim();
    final prompt = _promptController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = '请输入角色名称');
      return;
    }
    if (name.length > 6) {
      setState(() => _errorMessage = '角色名称最多6个字');
      return;
    }
    if (icon.isEmpty) {
      setState(() => _errorMessage = '请输入角色图标（1个字）');
      return;
    }
    if (prompt.isEmpty) {
      setState(() => _errorMessage = '请输入角色提示词');
      return;
    }
    if (prompt.length < 10) {
      setState(() => _errorMessage = '提示词至少10个字');
      return;
    }

    final persona = Persona(
      id: widget.persona?.id ?? const Uuid().v4(),
      name: name,
      icon: icon.characters.first,
      prompt: prompt,
      isBuiltIn: false,
      createdAt: widget.persona?.createdAt ?? DateTime.now(),
    );

    Navigator.of(context).pop(persona);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.panelColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: AppTheme.primaryGradient,
                    ),
                    child: const Center(
                      child: Icon(Icons.person_add_rounded,
                          size: 18, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditing ? '编辑角色' : '自定义角色',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close_rounded,
                        color: AppTheme.textSecondary, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 名称和图标（同一行）
              Row(
                children: [
                  // 图标输入
                  SizedBox(
                    width: 60,
                    child: TextField(
                      controller: _iconController,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(1),
                      ],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: '字',
                        counterText: '',
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 名称输入
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      maxLength: 6,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: '角色名称（最多6字）',
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 提示词输入
              const Text(
                '角色提示词',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TextField(
                  controller: _promptController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                  decoration: const InputDecoration(
                    hintText:
                        '描述这个角色的说话风格、口头禅、对不同消费的态度...\n\n例如：你是一个毒舌的财务顾问，喜欢用数据打脸...',
                    hintMaxLines: 5,
                    contentPadding: EdgeInsets.all(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 错误提示
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.primaryPink,
                    ),
                  ),
                ),

              // 按钮
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: AppTheme.textSecondary.withOpacity(0.3)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          '取消',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 46,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: MaterialButton(
                          onPressed: _save,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isEditing ? '保存修改' : '创建角色',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
