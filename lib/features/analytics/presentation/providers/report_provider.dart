import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../finance/presentation/providers/finance_provider.dart';
import '../../../../models/transaction_item.dart';

enum ReportPeriod { weekly, monthly, yearly, custom }
enum ReportViewType { graph, table }

final selectedReportPeriodProvider = StateProvider<ReportPeriod>((ref) => ReportPeriod.monthly);
final reportViewTypeProvider = StateProvider<ReportViewType>((ref) => ReportViewType.graph);
final customDateRangeProvider = StateProvider<DateTimeRange?>((ref) => null);

final filteredTransactionsProvider = Provider<AsyncValue<List<TransactionItem>>>((ref) {
  final asyncTransactions = ref.watch(transactionsStreamProvider);
  final period = ref.watch(selectedReportPeriodProvider);
  final customRange = ref.watch(customDateRangeProvider);

  return asyncTransactions.whenData((transactions) {
    final now = DateTime.now();
    DateTime? startDate;
    DateTime? endDate = now;

    switch (period) {
      case ReportPeriod.weekly:
        startDate = now.subtract(const Duration(days: 7));
        break;
      case ReportPeriod.monthly:
        startDate = DateTime(now.year, now.month, 1);
        break;
      case ReportPeriod.yearly:
        startDate = DateTime(now.year, 1, 1);
        break;
      case ReportPeriod.custom:
        if (customRange != null) {
          startDate = customRange.start;
          endDate = customRange.end;
        }
        break;
    }

    if (startDate == null) return transactions;

    return transactions.where((t) {
      return t.date.isAfter(startDate!) && t.date.isBefore(endDate!.add(const Duration(days: 1)));
    }).toList();
  });
});

final reportStatsProvider = Provider<AsyncValue<Map<String, double>>>((ref) {
  final asyncFiltered = ref.watch(filteredTransactionsProvider);
  
  return asyncFiltered.whenData((transactions) {
    double income = 0;
    double expense = 0;
    for (var t in transactions) {
      if (t.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return {
      'income': income,
      'expense': expense,
      'balance': income - expense,
    };
  });
});
