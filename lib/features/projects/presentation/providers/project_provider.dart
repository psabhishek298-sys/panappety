import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/isar_provider.dart';
import '../../../../models/project.dart';

final projectsStreamProvider = StreamProvider<List<Project>>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return isarService.listenToProjects();
});

class ProjectNotifier {
  final Ref ref;
  ProjectNotifier(this.ref);

  Future<void> addProject({
    required String name,
    required String clientName,
    required double budget,
    DateTime? deadline,
  }) async {
    final project = Project()
      ..name = name
      ..clientName = clientName
      ..budget = budget
      ..receivedAmount = 0.0
      ..deadline = deadline
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now()
      ..isCompleted = false;

    await ref.read(isarServiceProvider).saveProject(project);
  }

  Future<void> updateProject(Project project) async {
    project.updatedAt = DateTime.now();
    await ref.read(isarServiceProvider).saveProject(project);
  }

  Future<void> deleteProject(int id) async {
    await ref.read(isarServiceProvider).deleteProject(id);
  }

  Future<void> toggleCompletion(Project project) async {
    project.isCompleted = !project.isCompleted;
    project.updatedAt = DateTime.now();
    await ref.read(isarServiceProvider).saveProject(project);
  }
}

final projectNotifierProvider = Provider<ProjectNotifier>((ref) {
  return ProjectNotifier(ref);
});

// Helper providers for filtered lists
final ongoingProjectsProvider = Provider<AsyncValue<List<Project>>>((ref) {
  final asyncProjects = ref.watch(projectsStreamProvider);
  return asyncProjects.whenData((projects) => projects.where((p) => !p.isCompleted).toList());
});

final completedProjectsProvider = Provider<AsyncValue<List<Project>>>((ref) {
  final asyncProjects = ref.watch(projectsStreamProvider);
  return asyncProjects.whenData((projects) => projects.where((p) => p.isCompleted).toList());
});
