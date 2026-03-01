import 'package:hive/hive.dart';
import '../../domain/entities/expense.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 0)
class ExpenseModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late double amount;

  @HiveField(3)
  late String categoryId;

  @HiveField(4)
  late DateTime date;

  @HiveField(5)
  String? note;

  @HiveField(6)
  late bool isRecurring;

  @HiveField(7)
  String? recurringInterval;

  @HiveField(8)
  late DateTime createdAt;

  ExpenseModel();

  ExpenseModel.fromEntity(Expense expense) {
    id = expense.id;
    title = expense.title;
    amount = expense.amount;
    categoryId = expense.categoryId;
    date = expense.date;
    note = expense.note;
    isRecurring = expense.isRecurring;
    recurringInterval = expense.recurringInterval;
    createdAt = expense.createdAt;
  }

  Expense toEntity() {
    return Expense(
      id: id,
      title: title,
      amount: amount,
      categoryId: categoryId,
      date: date,
      note: note,
      isRecurring: isRecurring,
      recurringInterval: recurringInterval,
      createdAt: createdAt,
    );
  }
}
