class Product {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String image;
  final int categoryId;
  final int stock;
  final String status; // 'available', 'unavailable'
  final String createdAt;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.categoryId,
    required this.stock,
    required this.status,
    required this.createdAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      price: (map['price'] as num).toDouble(),
      image: map['image'],
      categoryId: map['categoryId'],
      stock: map['stock'],
      status: map['status'],
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'categoryId': categoryId,
      'stock': stock,
      'status': status,
      'createdAt': createdAt,
    };
  }

  bool get isAvailable => status == 'available' && stock > 0;
}
