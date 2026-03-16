import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../database/db_helper.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Category> _categories = [];
  
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final DBHelper _db = DBHelper.instance;

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    // Notify only if widgets are already listening, otherwise delay
    Future.microtask(() => notifyListeners());

    try {
      final cats = await _db.getCategories();
      _categories = cats.cast<Category>().toList();
      _products = await _db.getProducts();
    } catch (e) {
      _errorMessage = 'Không thể tải dữ liệu sản phẩm.';
      debugPrint('ProductProvider loadData Error: \$e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterByCategory(int? categoryId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _db.getProducts(categoryId: categoryId);
    } catch (e) {
      _errorMessage = 'Lỗi khi lọc sản phẩm.';
      debugPrint('ProductProvider filter Error: \$e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin functions
  Future<bool> addProduct(Product product) async {
    final id = await _db.insertProduct(product);
    if (id != null) {
      await loadData(); // Reload list
      return true;
    }
    return false;
  }

  Future<bool> updateProduct(Product product) async {
    final success = await _db.updateProduct(product);
    if (success) {
      await loadData();
    }
    return success;
  }

  Future<bool> deleteProduct(int id) async {
    final success = await _db.deleteProduct(id);
    if (success) {
      await loadData();
    }
    return success;
  }

  // Category admin functions
  Future<bool> addCategory(Category category) async {
    final id = await _db.insertCategory(category);
    if (id != null) {
      await loadData();
      return true;
    }
    return false;
  }

  Future<bool> updateCategory(Category category) async {
    final success = await _db.updateCategory(category);
    if (success) {
      await loadData();
    }
    return success;
  }

  Future<String?> deleteCategory(int id) async {
    final success = await _db.deleteCategory(id);
    if (!success) {
      return 'Không thể xoá danh mục này. Có thể danh mục đang chứa sản phẩm.';
    }
    await loadData();
    return null; // null means success
  }

}
