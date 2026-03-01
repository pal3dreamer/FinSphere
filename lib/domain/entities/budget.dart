import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  final String id;
  final double amount;
  final int month;
  final int year;
  final double spent;
  final DateTime createdAt;

  const Budget({
    required this.id,
    required this.amount,
    required this.month,
    required this.year,
    this.spent = 0,
    required this.createdAt,
  });

  double get remaining => amount - spent;
  double get percentage =>
      amount > 0 ? (spent / amount * 100).clamp(0, 100) : 0;
  bool get isOverBudget => spent > amount;

  Budget copyWith({
    String? id,
    double? amount,
    int? month,
    int? year,
    double? spent,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
      spent: spent ?? this.spent,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, amount, month, year, spent, createdAt];
}
