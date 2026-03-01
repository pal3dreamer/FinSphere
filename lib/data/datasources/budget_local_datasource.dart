import 'package:hive/hive.dart';
import '../models/budget_model.dart';

class BudgetLocalDataSource {
  static const String boxName = 'budgets';

  Box<BudgetModel> get _box => Hive.box<BudgetModel>(boxName);

  Future<BudgetModel?> getBudgetForMonth(int month, int year) async {
    try {
      return _box.values.firstWhere((b) => b.month == month && b.year == year);
    } catch (_) {
      return null;
    }
  }

  Future<void> setBudget(BudgetModel budget) async {
    final existing = await getBudgetForMonth(budget.month, budget.year);
    if (existing != null) {
      await _box.delete(existing.id);
    }
    await _box.put(budget.id, budget);
  }

  Future<void> updateSpent(int month, int year, double spent) async {
    final budget = await getBudgetForMonth(month, year);
    if (budget != null) {
      budget.spent = spent;
      await budget.save();
    }
  }

  Future<List<BudgetModel>> getAllBudgets() async {
    return _box.values.toList()..sort((a, b) {
      final yearCompare = b.year.compareTo(a.year);
      if (yearCompare != 0) return yearCompare;
      return b.month.compareTo(a.month);
    });
  }
}
