import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import 'repository_providers.dart';

class ExpenseState {
  final List<Expense> expenses;
  final bool isLoading;
  final String? error;
  final DateTime? filterStartDate;
  final DateTime? filterEndDate;
  final String? filterCategoryId;

  const ExpenseState({
    this.expenses = const [],
    this.isLoading = false,
    this.error,
    this.filterStartDate,
    this.filterEndDate,
    this.filterCategoryId,
  });

  ExpenseState copyWith({
    List<Expense>? expenses,
    bool? isLoading,
    String? error,
    DateTime? filterStartDate,
    DateTime? filterEndDate,
    String? filterCategoryId,
    bool clearError = false,
    bool clearFilters = false,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      filterStartDate: clearFilters
          ? null
          : filterStartDate ?? this.filterStartDate,
      filterEndDate: clearFilters ? null : filterEndDate ?? this.filterEndDate,
      filterCategoryId: clearFilters
          ? null
          : filterCategoryId ?? this.filterCategoryId,
    );
  }

  double get totalExpenses => expenses.fold(0, (sum, e) => sum + e.amount);

  Map<String, List<Expense>> get expensesByDate {
    final Map<String, List<Expense>> grouped = {};
    for (final expense in expenses) {
      final key =
          '${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}';
      grouped[key] = [...(grouped[key] ?? []), expense];
    }
    return grouped;
  }
}

class ExpenseNotifier extends StateNotifier<ExpenseState> {
  final ExpenseRepository _repository;
  final Uuid _uuid = const Uuid();

  ExpenseNotifier(this._repository) : super(const ExpenseState());

  Future<void> loadExpenses() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final expenses = await _repository.getAllExpenses();
      state = state.copyWith(expenses: expenses, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadExpensesByDateRange(DateTime start, DateTime end) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      filterStartDate: start,
      filterEndDate: end,
    );
    try {
      final expenses = await _repository.getExpensesByDateRange(start, end);
      state = state.copyWith(expenses: expenses, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadExpensesByCategory(String categoryId) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      filterCategoryId: categoryId,
    );
    try {
      final expenses = await _repository.getExpensesByCategory(categoryId);
      state = state.copyWith(expenses: expenses, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void clearFilters() {
    state = state.copyWith(clearFilters: true);
    loadExpenses();
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? note,
    bool isRecurring = false,
    String? recurringInterval,
  }) async {
    final expense = Expense(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      categoryId: categoryId,
      date: date,
      note: note,
      isRecurring: isRecurring,
      recurringInterval: recurringInterval,
      createdAt: DateTime.now(),
    );
    await _repository.addExpense(expense);
    await loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await _repository.updateExpense(expense);
    await loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    await _repository.deleteExpense(id);
    await loadExpenses();
  }

  Future<double> getTotalExpenses(DateTime start, DateTime end) async {
    return _repository.getTotalExpenses(start, end);
  }

  Future<Map<String, double>> getExpensesByCategoryGrouped(
    DateTime start,
    DateTime end,
  ) async {
    return _repository.getExpensesByCategoryGrouped(start, end);
  }

  Future<void> deleteAllExpenses() async {
    await _repository.deleteAllExpenses();
    await loadExpenses();
  }
}

final expenseProvider = StateNotifierProvider<ExpenseNotifier, ExpenseState>((
  ref,
) {
  return ExpenseNotifier(ref.read(expenseRepositoryProvider));
});
