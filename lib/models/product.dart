
class Product {
  final int? id;
  final String name;
  final String category;
  final String description;
  final String image;
  final int price;
  final String? createdAt;

  const Product({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
    this.createdAt,
  });

  // Mengubah data SQLite menjadi objek Product.
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      image: map['image'] as String,
      price: map['price'] as int,
      createdAt: map['created_at'] as String?,
    );
  }

  // Mengubah objek Product menjadi data SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'image': image,
      'price': price,
      'created_at': createdAt,
    };
  }
}
