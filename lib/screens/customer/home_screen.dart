import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/product_card.dart';
import '../../models/category.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = Provider.of<AuthProvider>(context, listen: false).currentUser?.id;
      if (userId != null) {
        Provider.of<CartProvider>(context, listen: false).loadCart(userId);
      }
    });
  }

  void _onCategorySelected(Category? category) {
    setState(() {
      _selectedCategoryId = category?.id;
    });
    Provider.of<ProductProvider>(context, listen: false).filterByCategory(_selectedCategoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rose Macaron'),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                     icon: const Icon(Icons.shopping_cart),
                     onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
             return const Center(child: CircularProgressIndicator(color: AppColors.deepRose));
          }
          if (provider.errorMessage != null) {
             return Center(
               child: Column(
                 mainAxisSize: MainAxisSize.min,
                 children: [
                   const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                   const SizedBox(height: 8),
                   Text(provider.errorMessage!),
                   TextButton(
                     onPressed: () => provider.loadData(),
                     child: const Text('Thử lại'),
                   ),
                 ],
               ),
             );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadData(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBanner(),
                const SizedBox(height: 24),
                _buildCategories(provider.categories),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sản phẩm nổi bật', style: Theme.of(context).textTheme.displaySmall),
                    Text('Xem tất cả', style: TextStyle(color: AppColors.deepRose, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildProductsGrid(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.petalPink,
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&q=80&w=1000'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black38, BlendMode.darken),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ngọt ngào hương vị', style: TextStyle(fontSize: 16, color: Colors.white70)),
          const SizedBox(height: 4),
          const Text('YÊU THƯƠNG', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepRose,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Mua ngay'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(List<Category> categories) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildCategoryChip('Tất cả', _selectedCategoryId == null, () => _onCategorySelected(null)),
          ...categories.map((cat) => _buildCategoryChip(
            cat.name, 
            _selectedCategoryId == cat.id, 
            () => _onCategorySelected(cat)
          )),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isActive, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.petalPink : AppColors.softBlossom,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isActive ? AppColors.deepRose : Colors.transparent),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? AppColors.berryDark : AppColors.mutedRose,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsGrid(ProductProvider provider) {
    if (provider.products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 32),
        child: Center(child: Text('Không tìm thấy sản phẩm nào.')),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: provider.products.length,
      itemBuilder: (context, index) {
        final product = provider.products[index];
        return ProductCard(
          product: product,
          onTap: () {
            // Navigate to detail
            Navigator.pushNamed(context, '/product-detail', arguments: product);
          },
          onAddToCart: () async {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            final cartProvider = Provider.of<CartProvider>(context, listen: false);
            final userId = authProvider.currentUser!.id!;
             final err = await cartProvider.addToCart(userId, product, 1);
             
             if (!context.mounted) return;
             
             if (err != null) {
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
             } else {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm vào giỏ hàng'), backgroundColor: Colors.green));
             }
          },
        );
      },
    );
  }
}
