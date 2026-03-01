import 'package:hive/hive.dart';
import '../models/category_model.dart';

class CategoryLocalDataSource {
  static const String boxName = 'categories';

  Box<CategoryModel> get _box => Hive.box<CategoryModel>(boxName);

  Future<List<CategoryModel>> getAllCategories() async {
    return _box.values.toList()..sort((a, b) {
      if (!a.isCustom && b.isCustom) return -1;
      if (a.isCustom && !b.isCustom) return 1;
      return a.name.compareTo(b.name);
    });
  }

  Future<CategoryModel?> getCategoryById(String id) async {
    try {
      return _box.values.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    await _box.put(category.id, category);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _box.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await _box.delete(id);
  }

  Future<void> initializeDefaultCategories(
    List<CategoryModel> defaultCategories,
  ) async {
    if (_box.isEmpty) {
      for (final category in defaultCategories) {
        await _box.put(category.id, category);
      }
    }
  }

  Future<bool> hasCategories() async {
    return _box.isNotEmpty;
  }
}
