class CartItem {
  final int? id;
  final int userId;
  final int productId;
  int quantity;

  CartItem({
    this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'],
      userId: map['userId'],
      productId: map['productId'],
      quantity: map['quantity'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'productId': productId,
      'quantity': quantity,
    };
  }
}
