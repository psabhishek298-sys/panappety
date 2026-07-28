import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../finance/presentation/providers/finance_provider.dart';
import '../providers/report_provider.dart';
import '../../../../models/transaction_item.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewType = ref.watch(reportViewTypeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: Icon(
              viewType == ReportViewType.graph ? Icons.table_chart_outlined : Icons.insert_chart_outlined,
              color: AppColors.neonBlue,
            ),
            onPressed: () {
              ref.read(reportViewTypeProvider.notifier).state = 
                viewType == ReportViewType.graph ? ReportViewType.table : ReportViewType.graph;
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodSelector(ref, context),
            const SizedBox(height: 25),
            _buildSummaryRow(ref),
            const SizedBox(height: 30),
            viewType == ReportViewType.graph ? _buildGraphView(ref) : _buildTableView(ref),
            const SizedBox(height: 30),
            _buildSectionTitle('Expense Categories'),
            const SizedBox(height: 15),
            _buildPieChart(ref),
            const SizedBox(height: 30),
            _buildSectionTitle('AI Business Report'),
            const SizedBox(height: 15),
            _buildAIReportCard(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildPeriodSelector(WidgetRef ref, BuildContext context) {
    final selectedPeriod = ref.watch(selectedReportPeriodProvider);
    final customRange = ref.watch(customDateRangeProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ReportPeriod.values.map((period) {
          final isSelected = selectedPeriod == period;
          String label = period.name[0].toUpperCase() + period.name.substring(1);
          
          if (period == ReportPeriod.custom && customRange != null) {
            label = '${DateFormat('MMM d').format(customRange.start)} - ${DateFormat('MMM d').format(customRange.end)}';
          }

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (selected) async {
                if (period == ReportPeriod.custom) {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppColors.neonBlue,
                            onPrimary: Colors.white,
                            surface: AppColors.surface,
                            onSurface: AppColors.textPrimary,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    ref.read(customDateRangeProvider.notifier).state = picked;
                    ref.read(selectedReportPeriodProvider.notifier).state = period;
                  }
                } else {
                  ref.read(selectedReportPeriodProvider.notifier).state = period;
                }
              },
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.neonBlue.withOpacity(0.2),
              labelStyle: TextStyle(
                color: isSelected ? AppColors.neonBlue : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryRow(WidgetRef ref) {
    final statsAsync = ref.watch(reportStatsProvider);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return statsAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const Text('Error loading stats'),
      data: (stats) {
        return Row(
          children: [
            Expanded(child: _buildSummaryItem('Income', currencyFormat.format(stats['income']), AppColors.success)),
            const SizedBox(width: 15),
            Expanded(child: _buildSummaryItem('Expense', currencyFormat.format(stats['expense']), AppColors.error)),
          ],
        );
      },
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildGraphView(WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);

    return transactionsAsync.when(
      loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => Text('Error: $e'),
      data: (transactions) {
        if (transactions.isEmpty) {
          return const GlassCard(
            height: 200,
            child: Center(child: Text('No data for this period')),
          );
        }

        // Group by date for the chart
        final Map<String, double> incomeData = {};
        final Map<String, double> expenseData = {};
        
        for (var t in transactions) {
          final day = DateFormat('dd').format(t.date);
          if (t.isIncome) {
            incomeData[day] = (incomeData[day] ?? 0) + t.amount;
          } else {
            expenseData[day] = (expenseData[day] ?? 0) + t.amount;
          }
        }

        final sortedDays = (incomeData.keys.toSet()..addAll(expenseData.keys)).toList()..sort();
        
        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Income vs Expense', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: transactions.map((t) => t.amount).reduce((a, b) => a > b ? a : b) * 1.2,
                    barTouchData: BarTouchData(enabled: true),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 && value.toInt() < sortedDays.length) {
                              return Text(sortedDays[value.toInt()], style: const TextStyle(fontSize: 10));
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(sortedDays.length, (index) {
                      final day = sortedDays[index];
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: incomeData[day] ?? 0,
                            color: AppColors.success,
                            width: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          BarChartRodData(
                            toY: expenseData[day] ?? 0,
                            color: AppColors.error,
                            width: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableView(WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return transactionsAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
      data: (transactions) {
        if (transactions.isEmpty) {
          return const GlassCard(child: Center(child: Text('No transactions found')));
        }

        return GlassCard(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.white.withOpacity(0.05)),
              columns: const [
                DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: transactions.map((t) {
                return DataRow(cells: [
                  DataCell(Text(DateFormat('dd MMM').format(t.date))),
                  DataCell(Text(t.category)),
                  DataCell(Text(t.isIncome ? 'Income' : 'Expense', 
                    style: TextStyle(color: t.isIncome ? AppColors.success : AppColors.error))),
                  DataCell(Text(currencyFormat.format(t.amount))),
                ]);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPieChart(WidgetRef ref) {
    final transactionsAsync = ref.watch(filteredTransactionsProvider);

    return transactionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Text('Error: $e'),
      data: (transactions) {
        final expenses = transactions.where((t) => !t.isIncome).toList();
        if (expenses.isEmpty) {
          return const GlassCard(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('No expenses recorded yet.')),
          );
        }

        final Map<String, double> categorySums = {};
        double totalExpense = 0;
        for (var t in expenses) {
          categorySums[t.category] = (categorySums[t.category] ?? 0) + t.amount;
          totalExpense += t.amount;
        }

        final colors = [AppColors.neonBlue, AppColors.neonPurple, AppColors.warning, AppColors.success, Colors.red, Colors.teal];
        int colorIdx = 0;

        List<PieChartSectionData> sections = [];
        List<Widget> legendItems = [];

        categorySums.forEach((category, amount) {
          final percent = (amount / totalExpense) * 100;
          final c = colors[colorIdx % colors.length];
          colorIdx++;

          sections.add(
            PieChartSectionData(
              color: c,
              value: percent,
              title: '${percent.toInt()}%',
              radius: 30,
              titleStyle: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          );

          legendItems.add(_buildLegendItem(category, c, '${percent.toStringAsFixed(1)}%'));
        });

        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 30,
                    sections: sections,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: legendItems,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(String label, Color color, String percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(percent,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildAIReportCard(WidgetRef ref) {
    final statsAsync = ref.watch(reportStatsProvider);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.neonBlue, AppColors.neonPurple],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI Business Report',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white10),
          const SizedBox(height: 12),
          statsAsync.when(
            data: (stats) => _buildReportLine('💰', 'Your balance for this period is ${currencyFormat.format(stats['balance'])}.'),
            loading: () => const Text('Calculating...'),
            error: (_, __) => const Text('Error'),
          ),
          _buildReportLine('💡', 'Try to keep your expenses below 30% of your income for better growth.'),
        ],
      ),
    );
  }

  Widget _buildReportLine(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
