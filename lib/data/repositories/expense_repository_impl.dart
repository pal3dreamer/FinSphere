import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_datasource.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDataSource _dataSource;

  ExpenseRepositoryImpl(this._dataSource);

  @override
  Future<List<Expense>> getAllExpenses() async {
    final models = await _dataSource.getAllExpenses();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Expense>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final models = await _dataSource.getExpensesByDateRange(start, end);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Expense>> getExpensesByCategory(String categoryId) async {
    final models = await _dataSource.getExpensesByCategory(categoryId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    final model = await _dataSource.getExpenseById(id);
    return model?.toEntity();
  }

  @override
  Future<void> addExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);
    await _dataSource.addExpense(model);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);
    await _dataSource.updateExpense(model);
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _dataSource.deleteExpense(id);
  }

  @override
  Future<double> getTotalExpenses(DateTime start, DateTime end) async {
    return _dataSource.getTotalExpenses(start, end);
  }

  @override
  Future<Map<String, double>> getExpensesByCategoryGrouped(
    DateTime start,
    DateTime end,
  ) async {
    return _dataSource.getExpensesByCategoryGrouped(start, end);
  }

  @override
  Future<void> deleteAllExpenses() async {
    await _dataSource.deleteAllExpenses();
  }
}
