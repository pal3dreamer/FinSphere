import 'package:hive/hive.dart';
import '../../domain/entities/budget.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 2)
class BudgetModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double amount;

  @HiveField(2)
  late int month;

  @HiveField(3)
  late int year;

  @HiveField(4)
  late double spent;

  @HiveField(5)
  late DateTime createdAt;

  BudgetModel();

  BudgetModel.fromEntity(Budget budget) {
    id = budget.id;
    amount = budget.amount;
    month = budget.month;
    year = budget.year;
    spent = budget.spent;
    createdAt = budget.createdAt;
  }

  Budget toEntity() {
    return Budget(
      id: id,
      amount: amount,
      month: month,
      year: year,
      spent: spent,
      createdAt: createdAt,
    );
  }
}
