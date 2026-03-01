import '../entities/budget.dart';

abstract class BudgetRepository {
  Future<Budget?> getBudgetForMonth(int month, int year);
  Future<void> setBudget(Budget budget);
  Future<void> updateSpent(int month, int year, double spent);
  Future<List<Budget>> getAllBudgets();
}
