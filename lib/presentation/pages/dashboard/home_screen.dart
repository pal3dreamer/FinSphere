import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/expense_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/budget_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/expense_list_item.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';
import '../expenses/expense_list_screen.dart';
import '../expenses/add_expense_screen.dart';
import '../analytics/analytics_screen.dart';
import '../categories/categories_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardTab(),
    const ExpenseListScreen(),
    const AnalyticsScreen(),
    const CategoriesScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(expenseProvider.notifier).loadExpenses();
    await ref.read(categoryProvider.notifier).loadCategories();

    final now = DateTime.now();
    await ref
        .read(budgetProvider.notifier)
        .loadBudgetForMonth(now.month, now.year);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Expenses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category_outlined),
              activeIcon: Icon(Icons.category),
              label: 'Categories',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddExpenseScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseState = ref.watch(expenseProvider);
    final categoryState = ref.watch(categoryProvider);
    final settings = ref.watch(settingsProvider);
    final budgetState = ref.watch(budgetProvider);

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final monthExpenses = expenseState.expenses
        .where(
          (e) =>
              e.date.isAfter(startOfMonth.subtract(const Duration(days: 1))) &&
              e.date.isBefore(endOfMonth.add(const Duration(days: 1))),
        )
        .toList();

    final monthTotal = monthExpenses.fold<double>(
      0,
      (sum, e) => sum + e.amount,
    );

    final todayExpenses = expenseState.expenses
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day,
        )
        .toList();

    final todayTotal = todayExpenses.fold<double>(
      0,
      (sum, e) => sum + e.amount,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(settingsProvider.notifier).toggleDarkMode();
            },
          ),
        ],
      ),
      body: expenseState.isLoading
          ? const LoadingIndicator(isList: true)
          : RefreshIndicator(
              onRefresh: () async {
                await ref.read(expenseProvider.notifier).loadExpenses();
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'This Month',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            CurrencyFormatter.format(
                              monthTotal,
                              currencyCode: settings.currency,
                            ),
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          if (budgetState.currentBudget != null) ...[
                            _buildBudgetProgress(
                              context,
                              budgetState.currentBudget!.amount,
                              budgetState.currentBudget!.spent,
                              settings.currency,
                              isDark,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: SummaryCard(
                                  title: 'Today',
                                  value: CurrencyFormatter.format(
                                    todayTotal,
                                    currencyCode: settings.currency,
                                  ),
                                  icon: Icons.today,
                                  iconColor: AppColors.primaryLight,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: SummaryCard(
                                  title: 'Transactions',
                                  value: monthExpenses.length.toString(),
                                  icon: Icons.receipt,
                                  iconColor: AppColors.secondaryLight,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recent Transactions',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  // Navigate to expenses tab
                                },
                                child: const Text('See All'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (expenseState.expenses.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.receipt_long,
                        title: 'No expenses yet',
                        subtitle: 'Add your first expense to get started',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= 5) return null;
                            final expense = expenseState.expenses[index];
                            final category = categoryState.getCategoryById(
                              expense.categoryId,
                            );
                            return ExpenseListItem(
                              expense: expense,
                              category: category,
                              currency: settings.currency,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddExpenseScreen(expense: expense),
                                  ),
                                );
                              },
                            );
                          },
                          childCount: expenseState.expenses.length > 5
                              ? 5
                              : expenseState.expenses.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
    );
  }

  Widget _buildBudgetProgress(
    BuildContext context,
    double budget,
    double spent,
    String currency,
    bool isDark,
  ) {
    final percentage = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final isOverBudget = spent > budget;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly Budget',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                '${(percentage * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isOverBudget
                      ? AppColors.errorLight
                      : (isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: (isDark
                  ? AppColors.dividerDark
                  : AppColors.dividerLight),
              valueColor: AlwaysStoppedAnimation(
                isOverBudget
                    ? AppColors.errorLight
                    : (isDark ? AppColors.primaryDark : AppColors.primaryLight),
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${CurrencyFormatter.format(spent, currencyCode: currency)} spent',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                '${CurrencyFormatter.format(budget, currencyCode: currency)} budget',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
          if (isOverBudget) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.errorLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: AppColors.errorLight,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Over budget!',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.errorLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
