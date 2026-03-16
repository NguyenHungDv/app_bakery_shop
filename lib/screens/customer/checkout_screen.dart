import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/order.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  String _paymentMethod = 'cod';

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _addressController.text = user.address;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _handleCheckout() async {
    if (_formKey.currentState!.validate()) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final cart = Provider.of<CartProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      final total = await cart.calculateTotal();

      final newOrder = Order(
        userId: auth.currentUser!.id!,
        totalPrice: total,
        status: 'Pending',
        paymentMethod: _paymentMethod,
        paymentStatus: _paymentMethod == 'momo' ? 'paid' : 'unpaid',
        shippingAddress: _addressController.text,
        createdAt: DateTime.now().toIso8601String(),
      );

      final err = await orderProvider.checkout(newOrder, cart.items);

      if (!mounted) return;

      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
      } else {
        Navigator.pushReplacementNamed(context, '/order-success');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: FutureBuilder<double>(
        future: Provider.of<CartProvider>(context, listen: false).calculateTotal(),
        builder: (context, snapshot) {
          final total = snapshot.data ?? 0.0;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text('Thông tin giao hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                   const SizedBox(height: 12),
                   CustomTextField(
                     controller: _addressController,
                     hintText: 'Nhập địa chỉ nhận hàng',
                     maxLines: 3,
                     validator: (value) {
                       if (value == null || value.trim().isEmpty) return 'Vui lòng nhập địa chỉ giao hàng';
                       if (value.trim().length < 10) return 'Địa chỉ quá ngắn, vui lòng nhập đầy đủ';
                       return null;
                     },
                   ),
                   const SizedBox(height: 24),
                   const Text('Phương thức thanh toán', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                   const SizedBox(height: 12),
                   _buildPaymentOption('Thanh toán tiền mặt (COD)', 'cod', Icons.money),
                   _buildPaymentOption('Thanh toán ví MoMo', 'momo', Icons.account_balance_wallet),
                   const SizedBox(height: 32),
                   Container(
                     padding: const EdgeInsets.all(16),
                     decoration: BoxDecoration(
                       color: AppColors.softBlossom,
                       borderRadius: BorderRadius.circular(12),
                     ),
                     child: Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         const Text('Tổng thanh toán:', style: TextStyle(fontWeight: FontWeight.bold)),
                         Text(Helpers.formatCurrency(total), style: const TextStyle(color: AppColors.deepRose, fontWeight: FontWeight.bold, fontSize: 18)),
                       ],
                     ),
                   ),
                   const SizedBox(height: 32),
                   Consumer<OrderProvider>(
                     builder: (context, orderProvider, _) {
                       return CustomButton(
                         text: 'Đặt hàng',
                         isLoading: orderProvider.isLoading,
                         onPressed: _handleCheckout,
                       );
                     },
                   )
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _buildPaymentOption(String title, String value, IconData icon) {
    return InkWell(
      onTap: () {
        setState(() => _paymentMethod = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border.all(
            color: _paymentMethod == value ? AppColors.deepRose : Colors.grey.shade300,
            width: 1.5
          ),
          borderRadius: BorderRadius.circular(12),
          color: _paymentMethod == value ? AppColors.petalPink.withValues(alpha: 0.2) : Colors.transparent,
        ),
        child: Row(
          children: [
             Icon(icon, color: _paymentMethod == value ? AppColors.deepRose : AppColors.mutedRose),
             const SizedBox(width: 16),
             Expanded(
               child: Text(title, style: TextStyle(
                 fontWeight: _paymentMethod == value ? FontWeight.bold : FontWeight.normal,
                 color: _paymentMethod == value ? AppColors.berryDark : AppColors.mutedRose,
               )),
             ),
             if (_paymentMethod == value)
               const Icon(Icons.check_circle, color: AppColors.deepRose),
             if (_paymentMethod != value)
               const Icon(Icons.circle_outlined, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
