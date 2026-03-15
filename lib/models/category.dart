class CategoryDrinks {
  final int id;
  final String name;

  CategoryDrinks({required this.id, required this.name});

  factory CategoryDrinks.fromJson(Map<String, dynamic> json) {
    return CategoryDrinks(id: json['id'] ?? 0, name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}