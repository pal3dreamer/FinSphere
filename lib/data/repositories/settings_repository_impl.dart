import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepositoryImpl(this._prefs);

  @override
  Future<AppSettings> getSettings() async {
    return AppSettings(
      currency: _prefs.getString(AppConstants.currencyKey) ?? 'USD',
      isDarkMode: _prefs.getBool(AppConstants.themeKey) ?? false,
      onboardingComplete: _prefs.getBool(AppConstants.onboardingKey) ?? false,
      monthlyBudget: _prefs.getDouble(AppConstants.monthlyBudgetKey),
      budgetAlertEnabled: _prefs.getBool('budget_alert_enabled') ?? true,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(AppConstants.currencyKey, settings.currency);
    await _prefs.setBool(AppConstants.themeKey, settings.isDarkMode);
    await _prefs.setBool(
      AppConstants.onboardingKey,
      settings.onboardingComplete,
    );
    if (settings.monthlyBudget != null) {
      await _prefs.setDouble(
        AppConstants.monthlyBudgetKey,
        settings.monthlyBudget!,
      );
    } else {
      await _prefs.remove(AppConstants.monthlyBudgetKey);
    }
    await _prefs.setBool('budget_alert_enabled', settings.budgetAlertEnabled);
  }

  @override
  Future<void> setDarkMode(bool isDarkMode) async {
    await _prefs.setBool(AppConstants.themeKey, isDarkMode);
  }

  @override
  Future<void> setCurrency(String currency) async {
    await _prefs.setString(AppConstants.currencyKey, currency);
  }

  @override
  Future<void> setOnboardingComplete(bool complete) async {
    await _prefs.setBool(AppConstants.onboardingKey, complete);
  }

  @override
  Future<void> setMonthlyBudget(double? budget) async {
    if (budget != null) {
      await _prefs.setDouble(AppConstants.monthlyBudgetKey, budget);
    } else {
      await _prefs.remove(AppConstants.monthlyBudgetKey);
    }
  }

  @override
  Future<void> setBudgetAlertEnabled(bool enabled) async {
    await _prefs.setBool('budget_alert_enabled', enabled);
  }
}
