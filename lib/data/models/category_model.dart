import 'package:hive/hive.dart';
import '../../domain/entities/category.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String icon;

  @HiveField(3)
  late int colorValue;

  @HiveField(4)
  late bool isCustom;

  @HiveField(5)
  late DateTime createdAt;

  CategoryModel();

  CategoryModel.fromEntity(Category category) {
    id = category.id;
    name = category.name;
    icon = category.icon;
    colorValue = category.colorValue;
    isCustom = category.isCustom;
    createdAt = category.createdAt;
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      icon: icon,
      colorValue: colorValue,
      isCustom: isCustom,
      createdAt: createdAt,
    );
  }
}
