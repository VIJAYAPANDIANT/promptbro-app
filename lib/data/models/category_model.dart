class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final int color;
  final int promptCount;
  final String description;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.promptCount,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      color: int.parse((json['color'] as String).replaceFirst('#', '0xFF')),
      promptCount: json['promptCount'] as int,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'color': '#${color.toRadixString(16).substring(2)}',
    'promptCount': promptCount,
    'description': description,
  };
}
