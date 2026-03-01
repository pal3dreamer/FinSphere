import 'package:hive/hive.dart';
import '../models/expense_model.dart';

class ExpenseLocalDataSource {
  static const String boxName = 'expenses';

  Box<ExpenseModel> get _box => Hive.box<ExpenseModel>(boxName);

  Future<List<ExpenseModel>> getAllExpenses() async {
    return _box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<List<ExpenseModel>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    return _box.values
        .where(
          (e) =>
              e.date.isAfter(start.subtract(const Duration(days: 1))) &&
              e.date.isBefore(end.add(const Duration(days: 1))),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<List<ExpenseModel>> getExpensesByCategory(String categoryId) async {
    return _box.values.where((e) => e.categoryId == categoryId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<ExpenseModel?> getExpenseById(String id) async {
    try {
      return _box.values.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _box.put(expense.id, expense);
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    await _box.put(expense.id, expense);
  }

  Future<void> deleteExpense(String id) async {
    await _box.delete(id);
  }

  Future<double> getTotalExpenses(DateTime start, DateTime end) async {
    final expenses = await getExpensesByDateRange(start, end);
    return expenses.fold<double>(0, (sum, e) => sum + e.amount);
  }

  Future<Map<String, double>> getExpensesByCategoryGrouped(
    DateTime start,
    DateTime end,
  ) async {
    final expenses = await getExpensesByDateRange(start, end);
    final Map<String, double> grouped = {};
    for (final expense in expenses) {
      grouped[expense.categoryId] =
          (grouped[expense.categoryId] ?? 0) + expense.amount;
    }
    return grouped;
  }

  Future<void> deleteAllExpenses() async {
    await _box.clear();
  }
}
