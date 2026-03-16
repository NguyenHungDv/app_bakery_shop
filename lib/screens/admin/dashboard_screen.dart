import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
       Provider.of<OrderProvider>(context, listen: false).loadOrders();
       Provider.of<ProductProvider>(context, listen: false).loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (context.mounted) {
                 Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
          )
        ],
      ),
      body: Consumer2<OrderProvider, ProductProvider>(
        builder: (context, orderProvider, productProvider, child) {
          if (orderProvider.isLoading || productProvider.isLoading) {
             return const Center(child: CircularProgressIndicator(color: AppColors.deepRose));
          }

          final orders = orderProvider.orders;
          final products = productProvider.products;

          final totalRevenue = orders
              .where((o) => o.status == 'Completed' || o.paymentStatus == 'paid')
              .fold(0.0, (sum, o) => sum + o.totalPrice);
          final pendingOrders = orders.where((o) => o.status == 'Pending').length;

          return RefreshIndicator(
            onRefresh: () async {
               await orderProvider.loadOrders();
               await productProvider.loadData();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                 Row(
                   children: [
                      Expanded(child: _buildStatCard('Doanh thu', Helpers.formatCurrency(totalRevenue), Icons.attach_money, Colors.green)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('Đơn chờ xử lý', pendingOrders.toString(), Icons.pending_actions, Colors.orange)),
                   ],
                 ),
                 const SizedBox(height: 16),
                 Row(
                   children: [
                      Expanded(child: _buildStatCard('Sản phẩm', products.length.toString(), Icons.cake, AppColors.deepRose)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('Tổng đơn hàng', orders.length.toString(), Icons.receipt, Colors.blue)),
                   ],
                 ),
                 const SizedBox(height: 32),
                 const Text('Quản lý hệ thống', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.berryDark)),
                 const SizedBox(height: 16),
                 _buildMenuTile(context, 'Quản lý Đơn hàng', Icons.receipt_long, '/admin-orders'),
                 _buildMenuTile(context, 'Quản lý Sản phẩm', Icons.inventory, '/admin-products'),
                 _buildMenuTile(context, 'Quản lý Danh mục', Icons.category, '/admin-categories'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Icon(icon, color: color, size: 32),
           const SizedBox(height: 12),
           Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
           const SizedBox(height: 4),
           Text(title, style: const TextStyle(color: AppColors.mutedRose, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, String title, IconData icon, String route) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
           padding: const EdgeInsets.all(8),
           decoration: BoxDecoration(color: AppColors.softBlossom, borderRadius: BorderRadius.circular(8)),
           child: Icon(icon, color: AppColors.deepRose),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }
}
