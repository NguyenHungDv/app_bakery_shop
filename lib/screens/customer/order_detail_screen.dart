import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../models/order_item.dart';
import '../../models/product.dart';
import '../../database/db_helper.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/order_status_badge.dart';
import '../../widgets/product_card.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final DBHelper _db = DBHelper.instance;
  List<OrderItem> _orderItems = [];
  final Map<int, Product> _productsCache = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    try {
      final items = await _db.getOrderItems(widget.order.id!);
      
      for (var item in items) {
        final prod = await _db.getProductById(item.productId);
        if (prod != null) {
          _productsCache[prod.id!] = prod;
        }
      }

      if (mounted) {
        setState(() {
          _orderItems = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
         setState(() {
           _isLoading = false;
         });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chi tiết đơn #${widget.order.id}')),
      body: _isLoading 
         ? const Center(child: CircularProgressIndicator(color: AppColors.deepRose))
         : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                 _buildStatusCard(),
                 const SizedBox(height: 16),
                 _buildInfoSection('Thông tin giao hàng', [
                   _buildRow('Địa chỉ:', widget.order.shippingAddress),
                   _buildRow('Thanh toán:', widget.order.paymentMethod.toUpperCase()),
                   _buildRow('Trạng thái:', widget.order.paymentStatus == 'paid' ? 'Đã thanh toán' : 'Chưa thanh toán'),
                   _buildRow('Ngày đặt:', Helpers.formatDate(widget.order.createdAt)),
                 ]),
                 const SizedBox(height: 16),
                 const Text('Sản phẩm', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                 const SizedBox(height: 8),
                 _buildOrderItemsList(),
                 const SizedBox(height: 16),
                 _buildTotalSection(),
              ],
            ),
         ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Trạng thái đơn hàng', style: TextStyle(fontWeight: FontWeight.bold)),
          OrderStatusBadge(status: widget.order.status),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
           const SizedBox(height: 12),
           ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: AppColors.mutedRose))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildOrderItemsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _orderItems.length,
      itemBuilder: (context, index) {
        final item = _orderItems[index];
        final product = _productsCache[item.productId];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
             color: Colors.white,
             borderRadius: BorderRadius.circular(12),
             boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
          ),
          child: Row(
             children: [
               ClipRRect(
                 borderRadius: BorderRadius.circular(8),
                 child: SizedBox(
                   width: 50, height: 50,
                   child: product == null ? const Icon(Icons.image) : ProductCard.buildProductImage(product.image),
                 ),
               ),
               const SizedBox(width: 12),
               Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(product?.name ?? 'Sản phẩm không tồn tại', style: const TextStyle(fontWeight: FontWeight.bold)),
                     const SizedBox(height: 4),
                     Text('${Helpers.formatCurrency(item.price)} x ${item.quantity}'),
                   ],
                 ),
               ),
             ],
          ),
        );
      },
    );
  }

  Widget _buildTotalSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softBlossom,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
         mainAxisAlignment: MainAxisAlignment.spaceBetween,
         children: [
           const Text('Tổng thanh toán', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
           Text(Helpers.formatCurrency(widget.order.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.deepRose)),
         ],
      ),
    );
  }
}
