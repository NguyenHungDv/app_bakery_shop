import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../database/db_helper.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final DBHelper _db = DBHelper.instance;

  AuthProvider() {
    _loadUserSession();
  }

  Future<void> _loadUserSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');
      if (userId != null) {
        _currentUser = await _db.getUserById(userId);
      }
    } catch (e) {
      debugPrint('Error loading session: \$e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _setLoading(true);

    try {
      if (email.trim().isEmpty || password.isEmpty) {
        _setLoading(false);
        return 'Vui lòng nhập đầy đủ thông tin';
      }
      final user = await _db.getUserByEmail(email.trim());
      if (user == null) {
        _setLoading(false);
        return 'Email không tồn tại';
      }
      if (user.password != password) {
        _setLoading(false);
        return 'Mật khẩu không đúng';
      }

      // Save session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', user.id!);
      _currentUser = user;
      
      _setLoading(false);
      return null; // Null means success
    } catch (e) {
      _setLoading(false);
      return 'Đã xảy ra lỗi hệ thống';
    }
  }

  Future<String?> register(User user, String confirmPassword) async {
    _setLoading(true);

    try {
      if (user.password != confirmPassword) {
        _setLoading(false);
        return 'Mật khẩu xác nhận không khớp';
      }
      final existing = await _db.getUserByEmail(user.email);
      if (existing != null) {
        _setLoading(false);
        return 'Email này đã được sử dụng';
      }

      final id = await _db.insertUser(user);
      if (id == null) {
         _setLoading(false);
         return 'Không thể tạo tài khoản, thử lại sau';
      }

      _setLoading(false);
      return null; // Success
    } catch (e) {
      _setLoading(false);
      return 'Đã xảy ra lỗi hệ thống';
    }
  }

  Future<String?> updateProfile(User updatedUser) async {
    _setLoading(true);

    try {
      final success = await _db.updateUser(updatedUser);
      if (!success) {
         _setLoading(false);
         return 'Không thể cập nhật hồ sơ, thử lại sau';
      }

      _currentUser = updatedUser;
      _setLoading(false);
      return null;
    } catch (e) {
      _setLoading(false);
      return 'Đã xảy ra lỗi hệ thống';
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
