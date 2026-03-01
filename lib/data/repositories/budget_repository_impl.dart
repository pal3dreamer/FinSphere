import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';
import '../models/budget_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource _dataSource;

  BudgetRepositoryImpl(this._dataSource);

  @override
  Future<Budget?> getBudgetForMonth(int month, int year) async {
    final model = await _dataSource.getBudgetForMonth(month, year);
    return model?.toEntity();
  }

  @override
  Future<void> setBudget(Budget budget) async {
    final model = BudgetModel.fromEntity(budget);
    await _dataSource.setBudget(model);
  }

  @override
  Future<void> updateSpent(int month, int year, double spent) async {
    await _dataSource.updateSpent(month, year, spent);
  }

  @override
  Future<List<Budget>> getAllBudgets() async {
    final models = await _dataSource.getAllBudgets();
    return models.map((m) => m.toEntity()).toList();
  }
}
