class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String icon;
  final String colorHex;
  final int quizCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description = '',
    this.icon = 'computer',
    this.colorHex = '#4F46E5',
    this.quizCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      icon: (json['icon'] ?? 'computer').toString(),
      colorHex: (json['colorHex'] ?? '#4F46E5').toString(),
      quizCount: (json['quizCount'] as num?)?.toInt() ?? 0,
    );
  }
}
