import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import 'repository_providers.dart';

class BudgetState {
  final Budget? currentBudget;
  final List<Budget> budgetHistory;
  final bool isLoading;
  final String? error;

  const BudgetState({
    this.currentBudget,
    this.budgetHistory = const [],
    this.isLoading = false,
    this.error,
  });

  BudgetState copyWith({
    Budget? currentBudget,
    List<Budget>? budgetHistory,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool clearCurrentBudget = false,
  }) {
    return BudgetState(
      currentBudget: clearCurrentBudget
          ? null
          : currentBudget ?? this.currentBudget,
      budgetHistory: budgetHistory ?? this.budgetHistory,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  final BudgetRepository _repository;
  final Uuid _uuid = const Uuid();

  BudgetNotifier(this._repository) : super(const BudgetState());

  Future<void> loadBudgetForMonth(int month, int year) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final budget = await _repository.getBudgetForMonth(month, year);
      state = state.copyWith(currentBudget: budget, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> setBudget({
    required double amount,
    required int month,
    required int year,
    double spent = 0,
  }) async {
    final budget = Budget(
      id: _uuid.v4(),
      amount: amount,
      month: month,
      year: year,
      spent: spent,
      createdAt: DateTime.now(),
    );
    await _repository.setBudget(budget);
    await loadBudgetForMonth(month, year);
    await loadBudgetHistory();
  }

  Future<void> updateSpent(int month, int year, double spent) async {
    await _repository.updateSpent(month, year, spent);
    await loadBudgetForMonth(month, year);
  }

  Future<void> loadBudgetHistory() async {
    try {
      final budgets = await _repository.getAllBudgets();
      state = state.copyWith(budgetHistory: budgets);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((
  ref,
) {
  return BudgetNotifier(ref.read(budgetRepositoryProvider));
});
