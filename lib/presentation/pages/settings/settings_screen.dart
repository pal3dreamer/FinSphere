import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/expense_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/budget_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _exportToCSV() async {
    final expenseState = ref.read(expenseProvider);
    final categoryState = ref.read(categoryProvider);
    final settings = ref.read(settingsProvider);

    if (expenseState.expenses.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No expenses to export')));
      return;
    }

    final List<List<dynamic>> rows = [
      ['Title', 'Amount', 'Category', 'Date', 'Note', 'Recurring'],
    ];

    for (final expense in expenseState.expenses) {
      final category = categoryState.getCategoryById(expense.categoryId);
      rows.add([
        expense.title,
        expense.amount,
        category?.name ?? 'Unknown',
        DateFormatter.formatDate(expense.date),
        expense.note ?? '',
        expense.isRecurring ? 'Yes' : 'No',
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'expenses_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(csv);

    await Share.shareXFiles([XFile(file.path)], subject: 'Expenses Export');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final budgetState = ref.watch(budgetProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _buildSection(isDark, 'Appearance', [
            _buildSwitchTile(
              isDark,
              'Dark Mode',
              'Switch between light and dark theme',
              Icons.dark_mode,
              settings.isDarkMode,
              () {
                ref.read(settingsProvider.notifier).toggleDarkMode();
              },
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(isDark, 'Currency', [
            _buildDropdownTile(
              isDark,
              'Currency',
              'Select your preferred currency',
              Icons.attach_money,
              settings.currency,
              AppConstants.defaultCurrencies,
              (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).setCurrency(value);
                }
              },
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(isDark, 'Budget', [
            _buildBudgetTile(isDark, settings, budgetState),
            _buildSwitchTile(
              isDark,
              'Budget Alerts',
              'Get notified when approaching budget limit',
              Icons.notifications,
              settings.budgetAlertEnabled,
              () {
                ref
                    .read(settingsProvider.notifier)
                    .setBudgetAlertEnabled(!settings.budgetAlertEnabled);
              },
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(isDark, 'Data', [
            _buildActionTile(
              isDark,
              'Export to CSV',
              'Export all expenses to a CSV file',
              Icons.file_download,
              _exportToCSV,
            ),
            _buildActionTile(
              isDark,
              'Delete All Data',
              'Remove all expenses and reset the app',
              Icons.delete_forever,
              () => _showDeleteDataDialog(context),
              isDestructive: true,
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(isDark, 'About', [
            _buildInfoTile(
              isDark,
              'Version',
              AppConstants.appVersion,
              Icons.info,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(bool isDark, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.titleMedium.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    bool isDark,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: (_) => onTap(),
        activeColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      ),
    );
  }

  Widget _buildDropdownTile(
    bool isDark,
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
          fontSize: 12,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionTile(
    bool isDark,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive
            ? AppColors.errorLight
            : (isDark ? AppColors.primaryDark : AppColors.primaryLight),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive
              ? AppColors.errorLight
              : (isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
          fontSize: 12,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(
    bool isDark,
    String title,
    String value,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
      ),
    );
  }

  Widget _buildBudgetTile(bool isDark, settings, budgetState) {
    final now = DateTime.now();
    final currentBudget = budgetState.currentBudget;

    return ListTile(
      leading: Icon(
        Icons.savings,
        color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      ),
      title: Text(
        'Monthly Budget',
        style: TextStyle(
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        currentBudget != null
            ? '${CurrencyFormatter.format(currentBudget.amount, currencyCode: settings.currency)} / month'
            : 'Not set',
        style: TextStyle(
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
          fontSize: 12,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.edit),
        onPressed: () => _showBudgetDialog(context, settings.currency),
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, String currency) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgetController = TextEditingController();
    final settings = ref.read(settingsProvider);

    if (settings.monthlyBudget != null) {
      budgetController.text = settings.monthlyBudget!.toString();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Monthly Budget'),
          content: TextField(
            controller: budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Budget Amount',
              hintText: 'Enter amount',
              prefixText: '${_getCurrencySymbol(currency)} ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                ref.read(settingsProvider.notifier).setMonthlyBudget(null);
                Navigator.of(context).pop();
              },
              child: const Text('Remove'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(budgetController.text);
                if (amount != null && amount > 0) {
                  ref.read(settingsProvider.notifier).setMonthlyBudget(amount);
                  final now = DateTime.now();
                  ref
                      .read(budgetProvider.notifier)
                      .setBudget(
                        amount: amount,
                        month: now.month,
                        year: now.year,
                      );
                }
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete All Data'),
          content: const Text(
            'Are you sure you want to delete all expenses? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorLight,
              ),
              onPressed: () async {
                await ref.read(expenseProvider.notifier).deleteAllExpenses();
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All data has been deleted')),
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  String _getCurrencySymbol(String code) {
    const symbols = {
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
    return symbols[code] ?? code;
  }
}
