import 'package:isar/isar.dart';

import '../models/project.dart';
import '../models/transaction_item.dart';
import '../models/user_settings.dart';
import 'package:path_provider/path_provider.dart';

class IsarService {
  late Future<Isar> db;

  IsarService() {
    db = openDB();
  }

  Future<Isar> openDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      return await Isar.open(
        [ProjectSchema, TransactionItemSchema, UserSettingsSchema],
        directory: dir.path,
        inspector: true,
      );
    }
    return Future.value(Isar.getInstance());
  }

  // --- User Settings ---
  Future<UserSettings> getSettings() async {
    final isar = await db;
    final settings = await isar.userSettings.where().findFirst();
    if (settings != null) return settings;
    
    // Create default settings if none exist
    final defaultSettings = UserSettings();
    await isar.writeTxn(() async {
      await isar.userSettings.put(defaultSettings);
    });
    return defaultSettings;
  }

  Future<void> saveSettings(UserSettings settings) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.userSettings.put(settings);
    });
  }

  // --- Projects ---
  Future<void> saveProject(Project project) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.projects.put(project);
    });
  }

  Future<void> deleteProject(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.projects.delete(id);
      // Optional: Delete related transactions or remove projectId link
      final transactions = await isar.transactionItems.filter().projectIdEqualTo(id).findAll();
      for (var t in transactions) {
        t.projectId = null;
        await isar.transactionItems.put(t);
      }
    });
  }

  Stream<List<Project>> listenToProjects() async* {
    final isar = await db;
    yield* isar.projects.where().watch(fireImmediately: true);
  }

  Future<List<Project>> getAllProjects() async {
    final isar = await db;
    return await isar.projects.where().findAll();
  }

  // --- Transactions ---
  Future<void> saveTransaction(TransactionItem transaction) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.transactionItems.put(transaction);
      
      // Update project received amount if it's income linked to a project
      if (transaction.isIncome && transaction.projectId != null) {
        final project = await isar.projects.get(transaction.projectId!);
        if (project != null) {
          project.receivedAmount += transaction.amount;
          project.updatedAt = DateTime.now();
          // Check if it should be marked as completed based on budget?
          // I will leave manual completion for now.
          await isar.projects.put(project);
        }
      }
    });
  }

  Future<void> deleteTransaction(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      // Revert project received amount if linked
      final transaction = await isar.transactionItems.get(id);
      if (transaction != null && transaction.isIncome && transaction.projectId != null) {
        final project = await isar.projects.get(transaction.projectId!);
        if (project != null) {
          project.receivedAmount -= transaction.amount;
          if (project.receivedAmount < 0) project.receivedAmount = 0;
          await isar.projects.put(project);
        }
      }
      
      await isar.transactionItems.delete(id);
    });
  }

  Stream<List<TransactionItem>> listenToTransactions() async* {
    final isar = await db;
    yield* isar.transactionItems.where().sortByDateDesc().watch(fireImmediately: true);
  }

  Future<List<TransactionItem>> getAllTransactions() async {
    final isar = await db;
    return await isar.transactionItems.where().sortByDateDesc().findAll();
  }
}
