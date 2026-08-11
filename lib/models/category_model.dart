class CategoryModel {
  final String id;
  final String title;
  final String icon;
  final String imageUrl;
  final String description;
  final int itemCount;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.title,
    required this.icon,
    required this.imageUrl,
    required this.description,
    this.itemCount = 0,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'icon': icon,
        'imageUrl': imageUrl,
        'description': description,
        'itemCount': itemCount,
        'isActive': isActive,
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'],
        title: json['title'],
        icon: json['icon'],
        imageUrl: json['imageUrl'] ?? '',
        description: json['description'] ?? '',
        itemCount: json['itemCount'] ?? 0,
        isActive: json['isActive'] ?? true,
      );
}
