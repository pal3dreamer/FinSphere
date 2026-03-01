import 'package:equatable/equatable.dart';

class AppSettings extends Equatable {
  final String currency;
  final bool isDarkMode;
  final bool onboardingComplete;
  final double? monthlyBudget;
  final bool budgetAlertEnabled;

  const AppSettings({
    this.currency = 'USD',
    this.isDarkMode = false,
    this.onboardingComplete = false,
    this.monthlyBudget,
    this.budgetAlertEnabled = true,
  });

  AppSettings copyWith({
    String? currency,
    bool? isDarkMode,
    bool? onboardingComplete,
    double? monthlyBudget,
    bool? budgetAlertEnabled,
  }) {
    return AppSettings(
      currency: currency ?? this.currency,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      budgetAlertEnabled: budgetAlertEnabled ?? this.budgetAlertEnabled,
    );
  }

  @override
  List<Object?> get props => [
    currency,
    isDarkMode,
    onboardingComplete,
    monthlyBudget,
    budgetAlertEnabled,
  ];
}
