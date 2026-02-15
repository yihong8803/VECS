class CategoryModel {
  final String id;
  final String image;
  final String nameEn;
  final String nameMs;

  const CategoryModel({
    required this.id,
    required this.image,
    required this.nameEn,
    required this.nameMs,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final en = json['en'] as Map<String, dynamic>? ?? {};
    final ms = json['ms'] as Map<String, dynamic>? ?? {};
    return CategoryModel(
      id: json['id'] as String? ?? '',
      image: json['image'] as String? ?? '',
      nameEn: en['name'] as String? ?? '',
      nameMs: ms['name'] as String? ?? '',
    );
  }

  String getName(String languageCode) {
    return languageCode == 'ms' ? nameMs : nameEn;
  }
}
