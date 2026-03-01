import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/repository_providers.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/category_provider.dart';
import 'presentation/pages/onboarding/onboarding_screen.dart';
import 'presentation/pages/dashboard/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeHive();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FinanceApp(),
    ),
  );
}

class FinanceApp extends ConsumerStatefulWidget {
  const FinanceApp({super.key});

  @override
  ConsumerState<FinanceApp> createState() => _FinanceAppState();
}

class _FinanceAppState extends ConsumerState<FinanceApp> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await ref.read(settingsProvider.notifier).loadSettings();
    await ref.read(categoryProvider.notifier).initializeCategories();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Finance Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: settings.onboardingComplete
          ? const HomeScreen()
          : const OnboardingScreen(),
    );
  }
}
