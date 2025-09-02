class Dish {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final bool isVegan;
  final String? imageUrl;

  Dish({
    this.id,
    required this.name,
    this.description,
    required this.price,
    this.isVegan = false,
    this.imageUrl,
  });

  // Convierte un Map (JSON) a un objeto Dish
  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'],
      isVegan: json['is_vegan'],
      imageUrl: json['image_url'],
    );
  }

  // Convierte un objeto Dish a un Map (JSON)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'is_vegan': isVegan,
      'image_url': imageUrl,
    };
  }
}
