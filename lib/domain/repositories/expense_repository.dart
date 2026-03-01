import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getAllExpenses();
  Future<List<Expense>> getExpensesByDateRange(DateTime start, DateTime end);
  Future<List<Expense>> getExpensesByCategory(String categoryId);
  Future<Expense?> getExpenseById(String id);
  Future<void> addExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String id);
  Future<double> getTotalExpenses(DateTime start, DateTime end);
  Future<Map<String, double>> getExpensesByCategoryGrouped(
    DateTime start,
    DateTime end,
  );
  Future<void> deleteAllExpenses();
}
