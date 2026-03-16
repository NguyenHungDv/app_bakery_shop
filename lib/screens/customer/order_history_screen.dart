import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/order_status_badge.dart';
import '../../models/order.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
         Provider.of<OrderProvider>(context, listen: false).loadOrders(userId: user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử đơn hàng')),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading) {
             return const Center(child: CircularProgressIndicator(color: AppColors.deepRose));
          }
          if (orderProvider.errorMessage != null) {
             return Center(child: Text(orderProvider.errorMessage!));
          }
          if (orderProvider.orders.isEmpty) {
             return Center(
               child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('Bạn chưa có đơn hàng nào', style: TextStyle(color: AppColors.mutedRose)),
                  ],
               ),
             );
          }

          return RefreshIndicator(
            onRefresh: () async {
               final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
               if (user != null) {
                  await orderProvider.loadOrders(userId: user.id);
               }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orderProvider.orders.length,
              itemBuilder: (context, index) {
                 final order = orderProvider.orders[index];
                 return _buildOrderCard(context, order);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/order-detail', arguments: order);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Đơn hàng #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const Divider(height: 24),
              _buildInfoRow('Ngày đặt:', Helpers.formatDate(order.createdAt)),
              const SizedBox(height: 8),
              _buildInfoRow('Tổng tiền:', Helpers.formatCurrency(order.totalPrice), isHighlight: true),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Text('Xem chi tiết', style: TextStyle(color: AppColors.deepRose, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.mutedRose)),
        Text(value, style: TextStyle(
          color: isHighlight ? AppColors.deepRose : AppColors.berryDark,
          fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
        )),
      ],
    );
  }
}
