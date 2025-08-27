class CategoryModel {
  final String name;
  final String descriptions;
  final String imageUrl;

  CategoryModel({required this.name, required this.descriptions, required this.imageUrl});

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      name: map['CategoryName'] ?? '',
      descriptions: map['Description'] ?? '',
      imageUrl: map['ImageFile'] ?? '',
    );
  }
}
