import 'package:isar/isar.dart';

part 'project.g.dart';

@collection
class Project {
  Id id = Isar.autoIncrement;

  late String name;
  
  late String clientName;
  
  late double budget;
  
  late double receivedAmount;
  
  DateTime? deadline;
  
  bool isCompleted = false;
  
  late DateTime createdAt;
  
  late DateTime updatedAt;

  // Helper method to calculate progress
  double get progress => budget > 0 ? (receivedAmount / budget).clamp(0.0, 1.0) : 0.0;
  
  // Helper to check if deadline is near (within 7 days)
  bool get isDeadlineNear {
    if (deadline == null || isCompleted) return false;
    final now = DateTime.now();
    final difference = deadline!.difference(now).inDays;
    return difference >= 0 && difference <= 7;
  }
}
