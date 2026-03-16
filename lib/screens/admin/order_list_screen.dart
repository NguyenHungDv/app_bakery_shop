import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/order_status_badge.dart';

class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  void _showUpdateStatusDialog(BuildContext context, Order order, OrderProvider provider) {
     String selectedStatus = order.status;
     final statuses = ['Pending', 'Confirmed', 'Preparing', 'Shipping', 'Completed', 'Cancelled'];

     showDialog(
       context: context,
       builder: (context) {
         return StatefulBuilder(
           builder: (context, setState) {
             return AlertDialog(
               title: Text('Cập nhật Đơn #\${order.id}'),
               content: DropdownButtonFormField<String>(
                 initialValue: selectedStatus,
                 decoration: const InputDecoration(labelText: 'Trạng thái'),
                 items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                 onChanged: (val) {
                   if (val != null) setState(() => selectedStatus = val);
                 },
               ),
               actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
                  ElevatedButton(
                    onPressed: () async {
                       await provider.updateOrderStatus(order.id!, selectedStatus);
                       if (context.mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepRose),
                    child: const Text('Lưu'),
                  )
               ],
             );
           }
         );
       }
     );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Đơn hàng')),
      body: Consumer<OrderProvider>(
        builder: (context, provider, child) {
           if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: AppColors.deepRose));
           }

           if (provider.orders.isEmpty) {
              return const Center(child: Text('Chưa có đơn hàng nào trong hệ thống.'));
           }

           return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.orders.length,
              itemBuilder: (context, index) {
                 final order = provider.orders[index];
                 return Card(
                   margin: const EdgeInsets.only(bottom: 12),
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
                                  Text('Đơn #\${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  OrderStatusBadge(status: order.status),
                               ],
                             ),
                             const Divider(height: 24),
                             Text('Khách hàng ID: \${order.userId}', style: const TextStyle(color: AppColors.mutedRose, fontSize: 12)),
                             const SizedBox(height: 4),
                             Text('Ngày đặt: \${Helpers.formatDate(order.createdAt)}', style: const TextStyle(color: AppColors.mutedRose, fontSize: 12)),
                             const SizedBox(height: 8),
                             Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                  Text(Helpers.formatCurrency(order.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.deepRose)),
                                  OutlinedButton(
                                    onPressed: () => _showUpdateStatusDialog(context, order, provider),
                                    style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        side: const BorderSide(color: Colors.blue),
                                        foregroundColor: Colors.blue,
                                    ),
                                    child: const Text('Cập nhật'),
                                  )
                               ],
                             )
                          ],
                       ),
                     ),
                   ),
                 );
              },
           );
        },
      ),
    );
  }
}
