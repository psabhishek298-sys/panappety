import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/isar_provider.dart';
import '../../../../models/user_settings.dart';

final settingsProvider = FutureProvider<UserSettings>((ref) async {
  final isarService = ref.watch(isarServiceProvider);
  return await isarService.getSettings();
});

class SettingsNotifier extends StateNotifier<AsyncValue<UserSettings>> {
  SettingsNotifier(this.ref) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  final Ref ref;

  Future<void> _loadSettings() async {
    try {
      final isarService = ref.read(isarServiceProvider);
      final settings = await isarService.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateName(String name) async {
    final currentState = state.value;
    if (currentState != null) {
      currentState.userName = name;
      await ref.read(isarServiceProvider).saveSettings(currentState);
      state = AsyncValue.data(currentState);
    }
  }

  Future<void> addCategory(String category, {required bool isIncome}) async {
    final currentState = state.value;
    if (currentState != null) {
      if (isIncome && !currentState.incomeCategories.contains(category)) {
        currentState.incomeCategories = [...currentState.incomeCategories, category];
      } else if (!isIncome && !currentState.expenseCategories.contains(category)) {
        currentState.expenseCategories = [...currentState.expenseCategories, category];
      }
      await ref.read(isarServiceProvider).saveSettings(currentState);
      state = AsyncValue.data(currentState); // trigger rebuild
    }
  }

  Future<void> removeCategory(String category, {required bool isIncome}) async {
    final currentState = state.value;
    if (currentState != null) {
      if (isIncome) {
        currentState.incomeCategories = currentState.incomeCategories.where((c) => c != category).toList();
      } else {
        currentState.expenseCategories = currentState.expenseCategories.where((c) => c != category).toList();
      }
      await ref.read(isarServiceProvider).saveSettings(currentState);
      state = AsyncValue.data(currentState);
    }
  }
}

final settingsNotifierProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<UserSettings>>((ref) {
  return SettingsNotifier(ref);
});
