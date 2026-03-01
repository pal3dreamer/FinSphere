import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'repository_providers.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const AppSettings());

  Future<void> loadSettings() async {
    final settings = await _repository.getSettings();
    state = settings;
  }

  Future<void> toggleDarkMode() async {
    final newValue = !state.isDarkMode;
    await _repository.setDarkMode(newValue);
    state = state.copyWith(isDarkMode: newValue);
  }

  Future<void> setCurrency(String currency) async {
    await _repository.setCurrency(currency);
    state = state.copyWith(currency: currency);
  }

  Future<void> setOnboardingComplete() async {
    await _repository.setOnboardingComplete(true);
    state = state.copyWith(onboardingComplete: true);
  }

  Future<void> setMonthlyBudget(double? budget) async {
    await _repository.setMonthlyBudget(budget);
    state = state.copyWith(monthlyBudget: budget);
  }

  Future<void> setBudgetAlertEnabled(bool enabled) async {
    await _repository.setBudgetAlertEnabled(enabled);
    state = state.copyWith(budgetAlertEnabled: enabled);
  }

  Future<void> completeSetup({
    required String currency,
    required double? monthlyBudget,
  }) async {
    final newSettings = state.copyWith(
      currency: currency,
      monthlyBudget: monthlyBudget,
      onboardingComplete: true,
    );
    await _repository.saveSettings(newSettings);
    state = newSettings;
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier(ref.read(settingsRepositoryProvider));
});
