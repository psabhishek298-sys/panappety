import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../projects/presentation/providers/project_provider.dart';
import '../providers/finance_provider.dart';
import '../../../../models/project.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTransactionSheet(),
    );
  }

  @override
  ConsumerState<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  bool _isIncome = true;
  String? _selectedCategory;
  Project? _selectedProject;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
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
      setState(() => _selectedDate = picked);
    }
  }

  void _saveTransaction() {
    if (_amountController.text.isEmpty || _selectedCategory == null) return;
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) return;

    ref.read(financeNotifierProvider).addTransaction(
      amount: amount,
      isIncome: _isIncome,
      category: _selectedCategory!,
      projectId: _selectedProject?.id,
      date: _selectedDate,
      note: _noteController.text.isEmpty ? null : _noteController.text,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);
    final projectsAsync = ref.watch(ongoingProjectsProvider);

    List<String> categories = [];
    if (settingsAsync is AsyncData) {
      categories = _isIncome 
          ? settingsAsync.value!.incomeCategories 
          : settingsAsync.value!.expenseCategories;
      
      if (_selectedCategory == null || !categories.contains(_selectedCategory)) {
        _selectedCategory = categories.isNotEmpty ? categories.first : null;
      }
    }

    List<Project> projects = [];
    if (projectsAsync is AsyncData) {
      projects = projectsAsync.value!;
      if (!projects.contains(_selectedProject)) {
        _selectedProject = null; // Reset if project was deleted
      }
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Transaction',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              // Income / Expense Toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassCard(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(child: _buildToggleButton('Income', _isIncome, () {
                        setState(() {
                          _isIncome = true;
                          _selectedCategory = null;
                        });
                      })),
                      Expanded(child: _buildToggleButton('Expense', !_isIncome, () {
                        setState(() {
                          _isIncome = false;
                          _selectedCategory = null;
                        });
                      })),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildLabel('Category'),
                    const SizedBox(height: 10),
                    if (categories.isEmpty) 
                      const Text('No categories found. Add them in settings.')
                    else 
                      _buildCategoryGrid(categories),
                    const SizedBox(height: 20),
                    _buildLabel('Amount (₹)'),
                    const SizedBox(height: 10),
                    _buildTextField('0.00', TextInputType.number, _amountController),
                    const SizedBox(height: 20),
                    _buildLabel('Link to Project (Optional)'),
                    const SizedBox(height: 10),
                    _buildProjectDropdown(projects),
                    const SizedBox(height: 20),
                    _buildLabel('Date'),
                    const SizedBox(height: 10),
                    _buildDatePicker(),
                    const SizedBox(height: 20),
                    _buildLabel('Notes (Optional)'),
                    const SizedBox(height: 10),
                    _buildTextField('Add a note...', TextInputType.multiline, _noteController, maxLines: 3),
                    const SizedBox(height: 30),
                    _buildSubmitButton(),
                    const SizedBox(height: 30),
                  ].animate(interval: 50.ms).fadeIn(delay: 300.ms).slideY(begin: 0.05),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToggleButton(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(colors: [AppColors.neonBlue, AppColors.neonPurple])
              : null,
          color: active ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    );
  }

  Widget _buildCategoryGrid(List<String> cats) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: cats.map((cat) {
        final selected = cat == _selectedCategory;
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = cat),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.neonBlue.withOpacity(0.15) : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? AppColors.neonBlue : Colors.white12,
              ),
            ),
            child: Text(
              cat,
              style: TextStyle(
                color: selected ? AppColors.neonBlue : AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextField(String hint, TextInputType type, TextEditingController controller, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildProjectDropdown(List<Project> projects) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Project?>(
          value: _selectedProject,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          hint: Text('None', style: TextStyle(color: AppColors.textSecondary)),
          style: const TextStyle(color: AppColors.textPrimary),
          items: [
            DropdownMenuItem<Project?>(value: null, child: const Text('None')),
            ...projects.map((p) => DropdownMenuItem(value: p, child: Text(p.name))),
          ],
          onChanged: (val) {
            setState(() {
              _selectedProject = val;
            });
          },
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('dd MMM yyyy').format(_selectedDate),
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const Icon(Icons.calendar_today, color: AppColors.neonBlue, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.neonBlue, AppColors.neonPurple],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextButton(
        onPressed: _saveTransaction,
        child: Text(
          _isIncome ? 'Add Income ✓' : 'Add Expense ✓',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
