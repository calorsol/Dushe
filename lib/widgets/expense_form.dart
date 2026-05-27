import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../constants/theme.dart';
import '../models/expense_record.dart';

class ExpenseForm extends StatefulWidget {
  final bool isLoading;
  final void Function(double amount, ExpenseCategory category, String note)
      onSubmit;

  const ExpenseForm({
    super.key,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  ExpenseCategory? _selectedCategory;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorMessage = null);

    // 验证金额
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      setState(() => _errorMessage = '请输入金额');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = '金额必须为正数');
      return;
    }
    if (amount < AppConstants.minAmount) {
      setState(() => _errorMessage = '金额不能小于 ${AppConstants.minAmount}');
      return;
    }
    if (amount > AppConstants.maxAmount) {
      setState(() => _errorMessage = '金额不能超过 ${AppConstants.maxAmount}');
      return;
    }

    // 检查小数位数
    if (amountText.contains('.')) {
      final decimals = amountText.split('.')[1];
      if (decimals.length > 2) {
        setState(() => _errorMessage = '金额最多保留2位小数');
        return;
      }
    }

    // 验证类别
    if (_selectedCategory == null) {
      setState(() => _errorMessage = '请选择消费类别');
      return;
    }

    widget.onSubmit(amount, _selectedCategory!, _noteController.text.trim());

    // 清空表单
    _amountController.clear();
    _noteController.clear();
    setState(() {
      _selectedCategory = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Text(
            'NEW EXPENSE',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          const Text(
            '今晚，又准备花什么冤枉钱？',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 18),

          // 金额输入
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: AppTheme.bgDark.withOpacity(0.48),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: AppTheme.primaryOrange.withOpacity(0.28),
              ),
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 16),
                  child: Text(
                    '¥',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9.]'),
                      ),
                      _AmountInputFormatter(),
                    ],
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: '0.00',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // 类别选择
          Text(
            'CATEGORY',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ExpenseCategory.values.map((cat) {
              final isSelected = _selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: isSelected
                        ? AppTheme.primaryPink.withOpacity(0.15)
                        : AppTheme.panelColorLight.withOpacity(0.5),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryPink.withOpacity(0.5)
                          : Colors.white.withOpacity(0.07),
                    ),
                  ),
                  child: Text(
                    cat.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? AppTheme.primaryPink : AppTheme.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 15),

          // 备注输入
          TextField(
            controller: _noteController,
            maxLength: AppConstants.maxNoteLength,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: '备注（选填，最多${AppConstants.maxNoteLength}字）',
              counterStyle: const TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 8),

          // 错误提示
          if (_errorMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primaryPink.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFFECDD3),
                ),
              ),
            ),
          const SizedBox(height: 15),

          // 提交按钮
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: widget.isLoading ? null : AppTheme.primaryGradient,
                color: widget.isLoading ? Colors.grey.withOpacity(0.3) : null,
                boxShadow: widget.isLoading
                    ? null
                    : [
                        BoxShadow(
                          color: AppTheme.primaryOrange.withOpacity(0.2),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                      ],
              ),
              child: MaterialButton(
                onPressed: widget.isLoading ? null : _submit,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  widget.isLoading ? '审判生成中...' : '接受审判',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: widget.isLoading
                        ? AppTheme.textSecondary
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 自定义金额输入格式化器：限制只能输入一个小数点，小数点后最多2位
class _AmountInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // 空值直接通过
    if (text.isEmpty) return newValue;

    // 不允许多个小数点
    if ('.'.allMatches(text).length > 1) return oldValue;

    // 不允许以多个0开头（除了 "0." 的情况）
    if (text.length > 1 && text.startsWith('0') && text[1] != '.') {
      return oldValue;
    }

    // 小数点后最多2位
    if (text.contains('.')) {
      final parts = text.split('.');
      if (parts[1].length > 2) return oldValue;
    }

    return newValue;
  }
}