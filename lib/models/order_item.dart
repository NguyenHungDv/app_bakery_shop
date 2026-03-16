class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final double price;
  final int quantity;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'],
      orderId: map['orderId'],
      productId: map['productId'],
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'orderId': orderId,
      'productId': productId,
      'price': price,
      'quantity': quantity,
    };
  }
}
