import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../database/db_helper.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];
  bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  final DBHelper _db = DBHelper.instance;

  Future<void> loadCart(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _db.getCartItems(userId);
    } catch (e) {
      debugPrint('Error loading cart \$e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addToCart(int userId, Product product, int quantity) async {
    // Check stock
    if (product.stock < quantity) {
      return 'Không đủ số lượng trong kho. Chỉ còn \${product.stock} sản phẩm.';
    }

    // Check existing
    int existingQuantity = 0;
    try {
      final existingItem = _items.firstWhere((i) => i.productId == product.id);
      existingQuantity = existingItem.quantity;
    } catch (e) {
      // Not found in cart
    }

    if (existingQuantity + quantity > product.stock) {
      return 'Tổng số lượng trong giỏ vượt quá tồn kho hiện tại.';
    }

    final cartItem = CartItem(
      userId: userId,
      productId: product.id!,
      quantity: quantity,
    );

    final resultId = await _db.insertCartItem(cartItem);
    if (resultId != null) {
      await loadCart(userId);
      return null; // Success
    }
    return 'Lỗi thêm vào giỏ hàng';
  }

  Future<String?> updateQuantity(int userId, CartItem item, int newQuantity, Product product) async {
    if (newQuantity <= 0) {
      return await removeItem(userId, item.id!);
    }
    if (newQuantity > product.stock) {
      return 'Không đủ số lượng trong kho.';
    }

    final success = await _db.updateCartItemQuantity(item.id!, newQuantity);
    if (success) {
      await loadCart(userId);
      return null;
    }
    return 'Lỗi cập nhật giỏ hàng';
  }

  Future<String?> removeItem(int userId, int cartItemId) async {
    final success = await _db.deleteCartItem(cartItemId);
    if (success) {
      await loadCart(userId);
      return null;
    }
    return 'Lỗi xóa sản phẩm khỏi giỏ';
  }

  Future<void> clearCart(int userId) async {
    await _db.clearCart(userId);
    await loadCart(userId);
  }

  Future<double> calculateTotal() async {
    double total = 0;
    for (var item in _items) {
      final prod = await _db.getProductById(item.productId);
      if (prod != null) {
        total += prod.price * item.quantity;
      }
    }
    return total;
  }
}
