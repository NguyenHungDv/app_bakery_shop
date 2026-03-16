import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../database/db_helper.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final DBHelper _db = DBHelper.instance;

  Future<void> loadOrders({int? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(() => notifyListeners());

    try {
      _orders = await _db.getOrders(userId: userId);
    } catch (e) {
      debugPrint('Error loading orders: \$e');
      _errorMessage = 'Không thể tải danh sách đơn hàng.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> checkout(Order order, List<CartItem> cartItems) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _db.createOrder(order, cartItems);
      if (success) {
        // success checkout
        return null;
      }
      return 'Có lỗi xảy ra trong quá trình đặt hàng.';
    } catch (e) {
       return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(int id, String status) async {
    final success = await _db.updateOrderStatus(id, status);
    if (success) {
      // Refresh order list if it exists in current loaded list
      final index = _orders.indexWhere((o) => o.id == id);
      if (index != -1) {
         final oldOrder = _orders[index];
         _orders[index] = Order(
           id: oldOrder.id,
           userId: oldOrder.userId,
           totalPrice: oldOrder.totalPrice,
           status: status,
           paymentMethod: oldOrder.paymentMethod,
           paymentStatus: oldOrder.paymentStatus,
           shippingAddress: oldOrder.shippingAddress,
           createdAt: oldOrder.createdAt,
         );
         notifyListeners();
      } else {
        await loadOrders();
      }
    }
    return success;
  }
}
