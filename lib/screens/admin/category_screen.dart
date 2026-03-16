import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/category.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_text_field.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  void _showCategoryDialog(BuildContext context, {Category? category}) {
    final nameController = TextEditingController(text: category?.name);
    final descController = TextEditingController(text: category?.description);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category == null ? 'Thêm Danh mục' : 'Sửa Danh mục'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: nameController, 
                hintText: 'Tên danh mục',
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Vui lòng nhập tên' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: descController, 
                hintText: 'Mô tả',
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Vui lòng nhập mô tả' : null,
              ),
            ],
          ),
        ),
        actions: [
           TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
           ElevatedButton(
             onPressed: () async {
                if (formKey.currentState!.validate()) {
                    final provider = Provider.of<ProductProvider>(context, listen: false);
                    final newCat = Category(
                       id: category?.id,
                       name: nameController.text.trim(),
                       description: descController.text.trim(),
                    );
                    
                    if (category == null) {
                       await provider.addCategory(newCat);
                    } else {
                       await provider.updateCategory(newCat);
                    }
                    if (context.mounted) Navigator.pop(context);
                }
             },
             style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepRose),
             child: const Text('Lưu', style: TextStyle(color: Colors.white)),
           )
        ],
      )
    );
  }

  Future<void> _handleDelete(BuildContext context, int id, ProductProvider provider) async {
     final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
           title: const Text('Xác nhận xoá'),
           content: const Text('Bạn có chắc chắn muốn xoá danh mục này?'),
           actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa', style: TextStyle(color: Colors.red))),
           ],
        )
     );

     if (confirm == true && context.mounted) {
        final err = await provider.deleteCategory(id);
        if (err != null && context.mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
        }
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Danh mục')),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
           if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: AppColors.deepRose));
           }
           if (provider.categories.isEmpty) {
              return const Center(child: Text('Chưa có danh mục nào.'));
           }

           return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.categories.length,
              itemBuilder: (context, index) {
                 final cat = provider.categories[index];
                 return Card(
                   margin: const EdgeInsets.only(bottom: 12),
                   child: ListTile(
                      title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(cat.description),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                           IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showCategoryDialog(context, category: cat)),
                           IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _handleDelete(context, cat.id!, provider)),
                        ],
                      ),
                   ),
                 );
              },
           );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(context),
        backgroundColor: AppColors.deepRose,
        child: const Icon(Icons.add),
      ),
    );
  }
}
