import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../finance/presentation/providers/finance_provider.dart';
import '../../../projects/presentation/providers/project_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, ref),
              const SizedBox(height: 30),
              _buildBalanceCard(ref),
              const SizedBox(height: 30),
              _buildSectionTitle('Quick Stats'),
              const SizedBox(height: 15),
              _buildStatsGrid(ref),
              const SizedBox(height: 30),
              _buildSectionTitle('Recent Activity'),
              const SizedBox(height: 15),
              _buildRecentActivity(ref),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    if (hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final userName = settingsAsync.when(
      data: (settings) => settings.userName ?? 'User',
      loading: () => '...',
      error: (_, __) => 'User',
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_getGreeting()},',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            Text(
              '$userName 👋',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
          },
          child: const CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.surface,
            child: Icon(Icons.person, color: AppColors.neonBlue),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2);
  }

  Widget _buildBalanceCard(WidgetRef ref) {
    final balanceAsync = ref.watch(balanceProvider);
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return GlassCard(
      height: 200,
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonPurple.withOpacity(0.2),
                    blurRadius: 100,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      'Total Balance',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.visibility_outlined, size: 16, color: AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 10),
                balanceAsync.when(
                  loading: () => const CircularProgressIndicator(color: AppColors.neonBlue),
                  error: (e, _) => Text('Error', style: TextStyle(color: AppColors.error)),
                  data: (balance) => Text(
                    currencyFormat.format(balance),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 600.ms).scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(WidgetRef ref) {
    final ongoingProjectsAsync = ref.watch(ongoingProjectsProvider);
    final totalIncomeAsync = ref.watch(totalIncomeProvider);
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    final activeCount = ongoingProjectsAsync.when(
      data: (projects) => projects.length.toString(),
      loading: () => '...',
      error: (_, __) => '!',
    );

    final totalIncomeStr = totalIncomeAsync.when(
      data: (income) => currencyFormat.format(income),
      loading: () => '...',
      error: (_, __) => '!',
    );

    return Row(
      children: [
        Expanded(child: _buildStatItem('Active', activeCount, Icons.work_outline, AppColors.neonBlue)),
        const SizedBox(width: 15),
        Expanded(child: _buildStatItem('Income', totalIncomeStr, Icons.payment, AppColors.success)),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 15),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return transactionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neonBlue)),
      error: (e, st) => Center(child: Text('Error: $e')),
      data: (transactions) {
        if (transactions.isEmpty) {
          return const Center(child: Text('No recent activity.'));
        }

        final recent = transactions.take(3).toList();

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recent.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final t = recent[index];
            return GlassCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: t.isIncome ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          DateFormat('dd MMM yyyy').format(t.date),
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${t.isIncome ? '+' : '-'} ${currencyFormat.format(t.amount)}',
                    style: TextStyle(
                      color: t.isIncome ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ).animate().fadeIn(delay: 600.ms);
      },
    );
  }
}
