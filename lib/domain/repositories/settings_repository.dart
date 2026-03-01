import '../entities/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> setDarkMode(bool isDarkMode);
  Future<void> setCurrency(String currency);
  Future<void> setOnboardingComplete(bool complete);
  Future<void> setMonthlyBudget(double? budget);
  Future<void> setBudgetAlertEnabled(bool enabled);
}
