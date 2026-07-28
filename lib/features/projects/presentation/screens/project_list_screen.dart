import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../models/project.dart';
import '../providers/project_provider.dart';
import 'add_project_sheet.dart';

class ProjectListScreen extends ConsumerWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Projects'),
          bottom: const TabBar(
            indicatorColor: AppColors.neonBlue,
            labelColor: AppColors.neonBlue,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(text: 'Ongoing'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ProjectListView(isCompleted: false),
            _ProjectListView(isCompleted: true),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => AddProjectSheet.show(context),
          backgroundColor: AppColors.neonBlue,
          child: const Icon(Icons.add, color: AppColors.background),
        ),
      ),
    );
  }
}

class _ProjectListView extends ConsumerWidget {
  final bool isCompleted;
  const _ProjectListView({required this.isCompleted});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = isCompleted 
        ? ref.watch(completedProjectsProvider) 
        : ref.watch(ongoingProjectsProvider);

    return projectsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neonBlue)),
      error: (e, st) => Center(child: Text('Error: $e')),
      data: (projects) {
        if (projects.isEmpty) {
          return Center(
            child: Text(
              isCompleted ? 'No completed projects yet.' : 'No ongoing projects. Add one!',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: projects.length,
          separatorBuilder: (_, __) => const SizedBox(height: 15),
          itemBuilder: (context, index) {
            return _buildProjectCard(context, ref, projects[index]);
          },
        );
      },
    );
  }

  Color _getDeadlineColor(DateTime? deadline) {
    if (deadline == null) return AppColors.textSecondary;
    final now = DateTime.now();
    final difference = deadline.difference(now).inDays;

    if (difference < 0) return AppColors.error; // Overdue
    if (difference < 3) return AppColors.error; // Red (Urgent)
    if (difference < 7) return AppColors.warning; // Yellow (Warning)
    return AppColors.success; // Green (Safe)
  }

  String _getDeadlineStatus(DateTime? deadline) {
    if (deadline == null) return 'No deadline';
    final now = DateTime.now();
    final difference = deadline.difference(now).inDays;

    if (difference < 0) return 'Overdue!';
    if (difference < 3) return 'Critical Zone';
    if (difference < 7) return 'Deadline approaching';
    return 'Safe Zone';
  }

  Widget _buildProjectCard(BuildContext context, WidgetRef ref, Project project) {
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      project.clientName,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
              PopupMenuButton(
                icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                color: AppColors.surface,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Project'),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(project.isCompleted ? 'Mark Ongoing' : 'Mark Completed'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: AppColors.error)),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'edit') {
                    AddProjectSheet.show(context, project: project);
                  } else if (value == 'toggle') {
                    ref.read(projectNotifierProvider).toggleCompletion(project);
                  } else if (value == 'delete') {
                    ref.read(projectNotifierProvider).deleteProject(project.id);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Budget', currencyFormat.format(project.budget)),
              _buildInfoItem('Received', currencyFormat.format(project.receivedAmount)),
              _buildProgressIndicator(project.progress),
            ],
          ),
          if (project.deadline != null) ...[
            const SizedBox(height: 15),
            const Divider(color: Colors.white10),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Deadline: ${DateFormat('dd MMM yyyy').format(project.deadline!)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (!project.isCompleted)
                  Text(
                    _getDeadlineStatus(project.deadline),
                    style: TextStyle(
                      color: _getDeadlineColor(project.deadline), 
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildProgressIndicator(double progress) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 45,
          height: 45,
          child: CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: progress >= 1.0 ? AppColors.success : AppColors.neonBlue,
            strokeWidth: 4,
          ),
        ),
        Text(
          '${(progress * 100).toInt()}%',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
