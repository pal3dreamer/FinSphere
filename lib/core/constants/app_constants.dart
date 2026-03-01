class AppConstants {
  AppConstants._();

  static const String appName = 'Finance Manager';
  static const String appVersion = '1.0.0';

  static const String currencyKey = 'currency_symbol';
  static const String themeKey = 'is_dark_mode';
  static const String onboardingKey = 'onboarding_complete';
  static const String monthlyBudgetKey = 'monthly_budget';

  static const int expensePageSize = 50;
  static const int maxCategoryNameLength = 20;
  static const int maxExpenseTitleLength = 50;
  static const int maxNoteLength = 200;

  static const List<String> defaultCategories = [
    'Food & Dining',
    'Transportation',
    'Shopping',
    'Entertainment',
    'Bills & Utilities',
    'Health',
    'Travel',
    'Education',
    'Groceries',
    'Other',
  ];

  static const List<String> defaultCurrencies = [
    'USD',
    'EUR',
    'GBP',
    'JPY',
    'CNY',
    'INR',
    'CAD',
    'AUD',
    'CHF',
    'BRL',
  ];

  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'JPY': '¥',
    'CNY': '¥',
    'INR': '₹',
    'CAD': 'CA\$',
    'AUD': 'A\$',
    'CHF': 'CHF',
    'BRL': 'R\$',
  };
}
