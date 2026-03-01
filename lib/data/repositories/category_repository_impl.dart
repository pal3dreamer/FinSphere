import 'package:uuid/uuid.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../core/constants/app_colors.dart';
import '../datasources/category_local_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource _dataSource;
  final Uuid _uuid = const Uuid();

  CategoryRepositoryImpl(this._dataSource);

  static const List<Map<String, dynamic>> _defaultCategories = [
    {'name': 'Food & Dining', 'icon': 'restaurant'},
    {'name': 'Transportation', 'icon': 'directions_car'},
    {'name': 'Shopping', 'icon': 'shopping_bag'},
    {'name': 'Entertainment', 'icon': 'movie'},
    {'name': 'Bills & Utilities', 'icon': 'receipt'},
    {'name': 'Health', 'icon': 'medical_services'},
    {'name': 'Travel', 'icon': 'flight'},
    {'name': 'Education', 'icon': 'school'},
    {'name': 'Groceries', 'icon': 'local_grocery_store'},
    {'name': 'Other', 'icon': 'more_horiz'},
  ];

  @override
  Future<List<Category>> getAllCategories() async {
    final models = await _dataSource.getAllCategories();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    final model = await _dataSource.getCategoryById(id);
    return model?.toEntity();
  }

  @override
  Future<void> addCategory(Category category) async {
    final model = CategoryModel.fromEntity(category);
    await _dataSource.addCategory(model);
  }

  @override
  Future<void> updateCategory(Category category) async {
    final model = CategoryModel.fromEntity(category);
    await _dataSource.updateCategory(model);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _dataSource.deleteCategory(id);
  }

  @override
  Future<void> initializeDefaultCategories() async {
    final categories = <CategoryModel>[];
    for (int i = 0; i < _defaultCategories.length; i++) {
      final cat = _defaultCategories[i];
      categories.add(
        CategoryModel()
          ..id = _uuid.v4()
          ..name = cat['name'] as String
          ..icon = cat['icon'] as String
          ..colorValue = AppColors.categoryColors[i].value
          ..isCustom = false
          ..createdAt = DateTime.now(),
      );
    }
    await _dataSource.initializeDefaultCategories(categories);
  }
}
