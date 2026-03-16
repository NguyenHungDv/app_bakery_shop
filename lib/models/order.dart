class Order {
  final int? id;
  final int userId;
  final double totalPrice;
  final String status; // Pending, Confirmed, Preparing, Shipping, Completed, Cancelled
  final String paymentMethod; // momo, cod
  final String paymentStatus; // paid, unpaid
  final String shippingAddress;
  final String createdAt;

  Order({
    this.id,
    required this.userId,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.shippingAddress,
    required this.createdAt,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      userId: map['userId'],
      totalPrice: (map['totalPrice'] as num).toDouble(),
      status: map['status'],
      paymentMethod: map['paymentMethod'],
      paymentStatus: map['paymentStatus'],
      shippingAddress: map['shippingAddress'],
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'totalPrice': totalPrice,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'shippingAddress': shippingAddress,
      'createdAt': createdAt,
    };
  }
  
  bool get canCancel => status == 'Pending';
}
