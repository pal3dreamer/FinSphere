import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/expense_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/expense_list_item.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';
import 'add_expense_screen.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseState = ref.watch(expenseProvider);
    final categoryState = ref.watch(categoryProvider);
    final settings = ref.watch(settingsProvider);

    var filteredExpenses = expenseState.expenses;

    if (_startDate != null && _endDate != null) {
      filteredExpenses = filteredExpenses
          .where(
            (e) =>
                e.date.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
                e.date.isBefore(_endDate!.add(const Duration(days: 1))),
          )
          .toList();
    }

    if (_selectedCategoryId != null) {
      filteredExpenses = filteredExpenses
          .where((e) => e.categoryId == _selectedCategoryId)
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_startDate != null || _selectedCategoryId != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  if (_startDate != null && _endDate != null)
                    Chip(
                      label: Text(
                        '${DateFormatter.formatShortDate(_startDate!)} - ${DateFormatter.formatShortDate(_endDate!)}',
                        style: AppTypography.bodySmall,
                      ),
                      onDeleted: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                        });
                        ref.read(expenseProvider.notifier).loadExpenses();
                      },
                    ),
                  if (_selectedCategoryId != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Chip(
                      label: Text(
                        categoryState
                                .getCategoryById(_selectedCategoryId!)
                                ?.name ??
                            'Category',
                        style: AppTypography.bodySmall,
                      ),
                      onDeleted: () {
                        setState(() {
                          _selectedCategoryId = null;
                        });
                        ref.read(expenseProvider.notifier).loadExpenses();
                      },
                    ),
                  ],
                ],
              ),
            ),
          Expanded(
            child: expenseState.isLoading
                ? const LoadingIndicator(isList: true)
                : filteredExpenses.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long,
                    title: 'No expenses found',
                    subtitle: _startDate != null || _selectedCategoryId != null
                        ? 'Try adjusting your filters'
                        : 'Add your first expense',
                    buttonText: 'Add Expense',
                    onButtonPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AddExpenseScreen(),
                        ),
                      );
                    },
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      await ref.read(expenseProvider.notifier).loadExpenses();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = filteredExpenses[index];
                        final category = categoryState.getCategoryById(
                          expense.categoryId,
                        );
                        return Dismissible(
                          key: Key(expense.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(
                              right: AppSpacing.lg,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorLight,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Expense'),
                                content: const Text(
                                  'Are you sure you want to delete this expense?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) {
                            ref
                                .read(expenseProvider.notifier)
                                .deleteExpense(expense.id);
                          },
                          child: ExpenseListItem(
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
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryState = ref.read(categoryProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Expenses',
                    style: AppTypography.headlineMedium.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Date Range',
                    style: AppTypography.titleMedium.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _startDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setModalState(() {
                                _startDate = picked;
                              });
                            }
                          },
                          child: Text(
                            _startDate != null
                                ? DateFormatter.formatShortDate(_startDate!)
                                : 'Start Date',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _endDate ?? DateTime.now(),
                              firstDate: _startDate ?? DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setModalState(() {
                                _endDate = picked;
                              });
                            }
                          },
                          child: Text(
                            _endDate != null
                                ? DateFormatter.formatShortDate(_endDate!)
                                : 'End Date',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Category',
                    style: AppTypography.titleMedium.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategoryId == null,
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedCategoryId = null;
                          });
                        },
                      ),
                      ...categoryState.categories.map((category) {
                        return ChoiceChip(
                          label: Text(category.name),
                          selected: _selectedCategoryId == category.id,
                          onSelected: (selected) {
                            setModalState(() {
                              _selectedCategoryId = selected
                                  ? category.id
                                  : null;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.of(context).pop();
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
