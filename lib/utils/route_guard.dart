import 'package:flutter/material.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/splash_screen.dart';
import '../models/order.dart';
import '../models/product.dart';

// Customer screens
import '../screens/customer/home_screen.dart';
import '../screens/customer/cart_screen.dart';
import '../screens/customer/checkout_screen.dart';
import '../screens/customer/profile_screen.dart';
import '../screens/customer/order_history_screen.dart';
import '../screens/customer/order_detail_screen.dart';
import '../screens/customer/product_detail_screen.dart';
import '../screens/customer/order_success_screen.dart';

// Admin screens
import '../screens/admin/dashboard_screen.dart';
import '../screens/admin/product_list_screen.dart';
import '../screens/admin/product_form_screen.dart';
import '../screens/admin/category_screen.dart';
import '../screens/admin/order_list_screen.dart';

class RouteGuard {
  static Route<dynamic> generateRoute(RouteSettings settings, AuthProvider authProvider) {
    final isLoggedIn = authProvider.currentUser != null;

    final protectedRoutes = [
      '/home', 
      '/cart', 
      '/checkout', 
      '/profile', 
      '/orders',
      '/order-detail',
      '/product-detail',
      '/order-success',
      '/admin-dashboard',
      '/admin-products',
      '/admin-product-form',
      '/admin-categories',
      '/admin-orders'
    ];

    if (protectedRoutes.contains(settings.name) && !isLoggedIn) {
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    }

    if (settings.name?.startsWith('/admin') == true) {
      if (authProvider.currentUser?.role != 'manager') {
         // unauthorized
         return MaterialPageRoute(builder: (_) => const Scaffold(body: Center(child: Text('Unauthorized access.'))));
      }
    }

    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/cart':   
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case '/checkout': 
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case '/orders':
        return MaterialPageRoute(builder: (_) => const OrderHistoryScreen());
      case '/order-success':
        return MaterialPageRoute(builder: (_) => const OrderSuccessScreen());
      case '/product-detail':
        final product = settings.arguments as Product;
        return MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product));
      case '/order-detail':
        final order = settings.arguments as Order;
        return MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order));
      case '/admin-dashboard':
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      case '/admin-products':
        return MaterialPageRoute(builder: (_) => const ProductListScreen());
      case '/admin-product-form':
        final product = settings.arguments as Product?;
        return MaterialPageRoute(builder: (_) => ProductFormScreen(product: product));
      case '/admin-categories':
        return MaterialPageRoute(builder: (_) => const CategoryScreen());
      case '/admin-orders':
        return MaterialPageRoute(builder: (_) => const OrderListScreen());
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}
