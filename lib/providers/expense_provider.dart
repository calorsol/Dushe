import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../models/expense_record.dart';
import '../services/expense_store.dart';

final expenseStoreProvider = Provider<ExpenseStore>((ref) => ExpenseStore());

final expenseListProvider =
    AsyncNotifierProvider<ExpenseListNotifier, List<ExpenseRecord>>(
  ExpenseListNotifier.new,
);

class ExpenseListNotifier extends AsyncNotifier<List<ExpenseRecord>> {
  @override
  Future<List<ExpenseRecord>> build() async {
    final store = ref.read(expenseStoreProvider);
    return store.getExpenses(limit: AppConstants.pageSize);
  }

  Future<void> addExpense(ExpenseRecord record) async {
    final store = ref.read(expenseStoreProvider);
    await store.saveExpense(record);
    ref.invalidateSelf();
  }

  Future<void> updateExpenseComment(
    String id,
    String comment,
    EmotionTag emotion,
  ) async {
    final store = ref.read(expenseStoreProvider);
    await store.updateExpense(id, {
      'comment': comment,
      'emotion': emotion.name,
    });
    ref.invalidateSelf();
  }

  Future<void> loadMore() async {
    final currentList = state.valueOrNull ?? [];
    final store = ref.read(expenseStoreProvider);
    final more = await store.getExpenses(
      limit: AppConstants.pageSize,
      offset: currentList.length,
    );
    state = AsyncData([...currentList, ...more]);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final allExpensesProvider = FutureProvider<List<ExpenseRecord>>((ref) async {
  final store = ref.read(expenseStoreProvider);
  return store.getAllExpenses();
});

final isGeneratingProvider = StateProvider<bool>((ref) => false);
