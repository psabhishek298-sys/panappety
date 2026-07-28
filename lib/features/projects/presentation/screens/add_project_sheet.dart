import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/project.dart';
import '../providers/project_provider.dart';

class AddProjectSheet extends ConsumerStatefulWidget {
  final Project? project;
  const AddProjectSheet({super.key, this.project});

  static void show(BuildContext context, {Project? project}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddProjectSheet(project: project),
    );
  }

  @override
  ConsumerState<AddProjectSheet> createState() => _AddProjectSheetState();
}

class _AddProjectSheetState extends ConsumerState<AddProjectSheet> {
  final _nameController = TextEditingController();
  final _clientController = TextEditingController();
  final _budgetController = TextEditingController();
  final _receivedController = TextEditingController();
  DateTime? _selectedDeadline;

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      _nameController.text = widget.project!.name;
      _clientController.text = widget.project!.clientName;
      _budgetController.text = widget.project!.budget.toString();
      _receivedController.text = widget.project!.receivedAmount.toString();
      _selectedDeadline = widget.project!.deadline;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _clientController.dispose();
    _budgetController.dispose();
    _receivedController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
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
      setState(() => _selectedDeadline = picked);
    }
  }

  void _saveProject() {
    if (_nameController.text.isEmpty || _clientController.text.isEmpty) return;
    final budget = double.tryParse(_budgetController.text) ?? 0.0;
    final received = double.tryParse(_receivedController.text) ?? 0.0;

    if (widget.project != null) {
      // Edit mode
      final updatedProject = widget.project!
        ..name = _nameController.text
        ..clientName = _clientController.text
        ..budget = budget
        ..receivedAmount = received
        ..deadline = _selectedDeadline;
      
      ref.read(projectNotifierProvider).updateProject(updatedProject);
    } else {
      // Create mode
      ref.read(projectNotifierProvider).addProject(
        name: _nameController.text,
        clientName: _clientController.text,
        budget: budget,
        deadline: _selectedDeadline,
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.project != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Project' : 'New Project', 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildLabel('Project Details'),
              const SizedBox(height: 10),
              _buildTextField('Project Name', _nameController),
              const SizedBox(height: 15),
              _buildTextField('Client Name', _clientController),
              const SizedBox(height: 25),
              _buildLabel('Financials'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildTextField('Budget (₹)', _budgetController, isNumber: true)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildTextField('Received (₹)', _receivedController, isNumber: true)),
                ],
              ),
              const SizedBox(height: 25),
              _buildLabel('Timeline'),
              const SizedBox(height: 10),
              _buildDatePicker(),
              const SizedBox(height: 40),
              _buildSubmitButton(isEdit),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {bool isNumber = false}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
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
              _selectedDeadline == null
                  ? 'Select Deadline'
                  : 'Deadline: ${DateFormat('dd/MM/yyyy').format(_selectedDeadline!)}',
              style: TextStyle(
                color: _selectedDeadline == null ? AppColors.textSecondary : AppColors.textPrimary,
              ),
            ),
            const Icon(Icons.calendar_today, color: AppColors.neonBlue, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(bool isEdit) {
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
        onPressed: _saveProject,
        child: Text(
          isEdit ? 'Save Changes' : 'Create Project',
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
