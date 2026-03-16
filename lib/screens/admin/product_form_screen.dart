import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product; // if null, it's create mode
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  
  int? _selectedCategoryId;
  String _status = 'available';
  String _imagePath = '';
  
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
       _nameController.text = widget.product!.name;
       _descController.text = widget.product!.description;
       _priceController.text = widget.product!.price.toInt().toString();
       _stockController.text = widget.product!.stock.toString();
       _selectedCategoryId = widget.product!.categoryId;
       _status = widget.product!.status;
       _imagePath = widget.product!.image;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
       if (_selectedCategoryId == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn danh mục')));
          return;
       }
       setState(() => _isSaving = true);
       
       final provider = Provider.of<ProductProvider>(context, listen: false);
       final newProd = Product(
          id: widget.product?.id,
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          image: _imagePath,
          categoryId: _selectedCategoryId!,
          stock: int.parse(_stockController.text.trim()),
          status: _status,
          createdAt: widget.product?.createdAt ?? DateTime.now().toIso8601String(),
       );

       bool success;
       if (widget.product == null) {
          success = await provider.addProduct(newProd);
       } else {
          success = await provider.updateProduct(newProd);
       }

       if (!mounted) return;
       setState(() => _isSaving = false);

       if (success) {
          Navigator.pop(context); // Go back
       } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi khi lưu sản phẩm'), backgroundColor: Colors.red));
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product == null ? 'Thêm Sản phẩm' : 'Sửa Sản phẩm')),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: InkWell(
                      onTap: _pickImage,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                           color: AppColors.softBlossom,
                           borderRadius: BorderRadius.circular(16),
                           border: Border.all(color: AppColors.deepRose, width: 2, style: BorderStyle.solid),
                        ),
                        child: _imagePath.isEmpty
                           ? const Column(
                               mainAxisAlignment: MainAxisAlignment.center,
                               children: [
                                 Icon(Icons.add_a_photo, size: 40, color: AppColors.deepRose),
                                 SizedBox(height: 8),
                                 Text('Chọn ảnh', style: TextStyle(color: AppColors.deepRose)),
                               ],
                             )
                           : ClipRRect(
                               borderRadius: BorderRadius.circular(14),
                               child: Image.file(File(_imagePath), fit: BoxFit.cover),
                             )
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _nameController,
                    hintText: 'Tên sản phẩm*',
                    validator: (v) {
                       if (v == null || v.trim().isEmpty) return 'Vui lòng nhập tên';
                       if (v.trim().length > 100) return 'Tối đa 100 ký tự';
                       return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedCategoryId,
                    decoration: const InputDecoration(labelText: 'Danh mục*'),
                    items: provider.categories.map((cat) {
                       return DropdownMenuItem(value: cat.id, child: Text(cat.name));
                    }).toList(),
                    onChanged: (val) {
                       setState(() => _selectedCategoryId = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                       Expanded(
                         child: CustomTextField(
                           controller: _priceController,
                           hintText: 'Giá*',
                           keyboardType: TextInputType.number,
                           validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Vui lòng nhập giá';
                              final num = double.tryParse(v.trim());
                              if (num == null || num <= 0) return 'Giá k hợp lệ';
                              return null;
                           },
                         ),
                       ),
                       const SizedBox(width: 16),
                       Expanded(
                         child: CustomTextField(
                           controller: _stockController,
                           hintText: 'Tồn kho*',
                           keyboardType: TextInputType.number,
                           validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Vui lòng nhập SL';
                              final num = int.tryParse(v.trim());
                              if (num == null || num < 0) return 'SL k hợp lệ';
                              return null;
                           },
                         ),
                       ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Trạng thái'),
                    items: const [
                       DropdownMenuItem(value: 'available', child: Text('Đang bán')),
                       DropdownMenuItem(value: 'unavailable', child: Text('Ngừng bán')),
                    ],
                    onChanged: (val) {
                       if (val != null) setState(() => _status = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descController,
                    hintText: 'Mô tả ngắn...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    text: 'Lưu sản phẩm',
                    isLoading: _isSaving,
                    onPressed: _saveProduct,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
