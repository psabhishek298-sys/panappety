import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _updateName() {
    if (_nameController.text.isNotEmpty) {
      ref.read(settingsNotifierProvider.notifier).updateName(_nameController.text);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name updated successfully'), backgroundColor: AppColors.success),
      );
    }
  }

  void _addCategory(bool isIncome) {
    if (_categoryController.text.isNotEmpty) {
      ref.read(settingsNotifierProvider.notifier).addCategory(_categoryController.text, isIncome: isIncome);
      _categoryController.clear();
      Navigator.pop(context); // Close dialog
    }
  }

  void _showAddCategoryDialog(bool isIncome) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Add ${isIncome ? "Income" : "Expense"} Category'),
        content: TextField(
          controller: _categoryController,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Category Name',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.neonBlue)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => _addCategory(isIncome),
            child: const Text('Add', style: TextStyle(color: AppColors.neonBlue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) {
          if (_nameController.text.isEmpty && settings.userName != null) {
            _nameController.text = settings.userName!;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Your Name',
                          labelStyle: TextStyle(color: AppColors.textSecondary),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: AppColors.success),
                      onPressed: _updateName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Income Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.neonBlue),
                    onPressed: () => _showAddCategoryDialog(true),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: settings.incomeCategories.map((c) => Chip(
                  label: Text(c, style: const TextStyle(color: AppColors.textPrimary)),
                  backgroundColor: AppColors.surface,
                  deleteIconColor: AppColors.error,
                  onDeleted: () {
                    ref.read(settingsNotifierProvider.notifier).removeCategory(c, isIncome: true);
                  },
                )).toList(),
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Expense Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.neonBlue),
                    onPressed: () => _showAddCategoryDialog(false),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: settings.expenseCategories.map((c) => Chip(
                  label: Text(c, style: const TextStyle(color: AppColors.textPrimary)),
                  backgroundColor: AppColors.surface,
                  deleteIconColor: AppColors.error,
                  onDeleted: () {
                    ref.read(settingsNotifierProvider.notifier).removeCategory(c, isIncome: false);
                  },
                )).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}
