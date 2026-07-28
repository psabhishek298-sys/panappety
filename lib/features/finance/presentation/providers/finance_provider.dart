import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/isar_provider.dart';
import '../../../../models/transaction_item.dart';

final transactionsStreamProvider = StreamProvider<List<TransactionItem>>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return isarService.listenToTransactions();
});

class FinanceNotifier {
  final Ref ref;
  FinanceNotifier(this.ref);

  Future<void> addTransaction({
    required double amount,
    required bool isIncome,
    required String category,
    int? projectId,
    required DateTime date,
    String? note,
  }) async {
    final transaction = TransactionItem()
      ..amount = amount
      ..isIncome = isIncome
      ..category = category
      ..projectId = projectId
      ..date = date
      ..note = note
      ..createdAt = DateTime.now();

    await ref.read(isarServiceProvider).saveTransaction(transaction);
  }

  Future<void> deleteTransaction(int id) async {
    await ref.read(isarServiceProvider).deleteTransaction(id);
  }
}

final financeNotifierProvider = Provider<FinanceNotifier>((ref) {
  return FinanceNotifier(ref);
});

// Derived states for UI
final totalIncomeProvider = Provider<AsyncValue<double>>((ref) {
  final asyncTransactions = ref.watch(transactionsStreamProvider);
  return asyncTransactions.whenData((transactions) {
    return transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  });
});

final totalExpenseProvider = Provider<AsyncValue<double>>((ref) {
  final asyncTransactions = ref.watch(transactionsStreamProvider);
  return asyncTransactions.whenData((transactions) {
    return transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  });
});

final balanceProvider = Provider<AsyncValue<double>>((ref) {
  final asyncIncome = ref.watch(totalIncomeProvider);
  final asyncExpense = ref.watch(totalExpenseProvider);

  if (asyncIncome is AsyncData && asyncExpense is AsyncData) {
    return AsyncValue.data(asyncIncome.value! - asyncExpense.value!);
  } else if (asyncIncome is AsyncLoading || asyncExpense is AsyncLoading) {
    return const AsyncValue.loading();
  } else {
    return AsyncValue.error('Error calculating balance', StackTrace.current);
  }
});
