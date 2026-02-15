import 'package:vecs/core/data/data_storage.dart';
import '../models/category_model.dart';

class CategoryService {
  static Future<List<CategoryModel>> loadCategories() async {
    final list = await DataStorage.loadCategories();
    return list.map((e) => CategoryModel.fromJson(e)).toList();
  }

  static Future<void> saveCategories(List<CategoryModel> categories) async {
    final list = categories.map((c) => _categoryToMap(c)).toList();
    await DataStorage.saveCategories(list);
  }

  static Map<String, dynamic> _categoryToMap(CategoryModel c) {
    return {
      'id': c.id,
      'image': c.image,
      'en': {'name': c.nameEn},
      'ms': {'name': c.nameMs},
    };
  }
}
