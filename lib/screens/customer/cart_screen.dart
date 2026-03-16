import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/product_card.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Future<void> _proceedToCheckout() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Giỏ hàng đang trống!')));
      return;
    }

    // Validate stock before navigating
    final productProvider = Provider.of<ProductProvider>(context, listen: false); // Make sure it has products loaded 
    for(var item in cart.items) {
      try {
        final _ = productProvider.products.firstWhere((p) => p.id == item.productId && p.stock >= item.quantity);
      } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sản phẩm ID ${item.productId} không đủ kho hoặc không tồn tại.')));
          return;
      }
    }

    Navigator.pushNamed(context, '/checkout');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.isLoading) {
             return const Center(child: CircularProgressIndicator(color: AppColors.deepRose));
          }
          if (cart.items.isEmpty) {
             return Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                    const Icon(Icons.shopping_basket_outlined, size: 80, color: AppColors.mutedRose),
                    const SizedBox(height: 16),
                    const Text('Giỏ hàng của bạn đang trống'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepRose, foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(context), 
                      child: const Text('Tiếp tục mua sắm'))
                 ],
               ),
             );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                     final item = cart.items[index];
                     final product = Provider.of<ProductProvider>(context, listen: false).products.firstWhere((p) => p.id == item.productId);
                     return _buildCartItemTile(context, item, product);
                  },
                ),
              ),
              _buildBottomSummary(cart),
            ],
          );
        },
      )
    );
  }

  Widget _buildCartItemTile(BuildContext context, dynamic item, dynamic product) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final userId = Provider.of<AuthProvider>(context, listen: false).currentUser!.id!;

    return Dismissible(
       key: Key(item.id.toString()),
       direction: DismissDirection.endToStart,
       onDismissed: (_) {
         cart.removeItem(userId, item.id);
       },
       background: Container(
         alignment: Alignment.centerRight,
         padding: const EdgeInsets.only(right: 20),
         margin: const EdgeInsets.only(bottom: 16),
         decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
         child: const Icon(Icons.delete, color: Colors.white),
       ),
       child: Container(
         margin: const EdgeInsets.only(bottom: 16),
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
                   width: 70, height: 70, 
                   child: ProductCard.buildProductImage(product.image)
               ),
             ),
             const SizedBox(width: 12),
             Expanded(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                   const SizedBox(height: 4),
                   Text(Helpers.formatCurrency(product.price), style: const TextStyle(color: AppColors.deepRose, fontWeight: FontWeight.bold)),
                 ],
               ),
             ),
             Row(
               children: [
                 IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: AppColors.mutedRose), 
                    onPressed: () => cart.updateQuantity(userId, item, item.quantity - 1, product)
                 ),
                 Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                 IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: AppColors.deepRose), 
                    onPressed: () => cart.updateQuantity(userId, item, item.quantity + 1, product)
                 ),
               ],
             )
           ],
         ),
       ),
    );
  }

  Widget _buildBottomSummary(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Column(
           mainAxisSize: MainAxisSize.min,
           children: [
              FutureBuilder<double>(
                 future: cart.calculateTotal(),
                 builder: (context, snapshot) {
                    final total = snapshot.data ?? 0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                         const Text('Tổng thanh toán', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                         Text(Helpers.formatCurrency(total), style: const TextStyle(fontSize: 18, color: AppColors.deepRose, fontWeight: FontWeight.bold)),
                      ],
                    );
                 },
              ),
              const SizedBox(height: 16),
              CustomButton(text: 'Tiến hành đặt hàng', onPressed: _proceedToCheckout)
           ],
        ),
      ),
    );
  }
}
