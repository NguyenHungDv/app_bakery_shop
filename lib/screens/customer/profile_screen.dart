import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

import '../../widgets/custom_text_field.dart';
import '../../models/user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _showEditProfileDialog(BuildContext context, User currentUser) {
    final nameController = TextEditingController(text: currentUser.name);
    final phoneController = TextEditingController(text: currentUser.phone);
    final addressController = TextEditingController(text: currentUser.address);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cập nhật hồ sơ'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    controller: nameController,
                    hintText: 'Họ và tên',
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nhập họ tên' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: phoneController,
                    hintText: 'Số điện thoại',
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nhập SĐT' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: addressController,
                    hintText: 'Địa chỉ',
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nhập địa chỉ' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Huỷ', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepRose, foregroundColor: Colors.white),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                   final updatedUser = User(
                     id: currentUser.id,
                     name: nameController.text.trim(),
                     email: currentUser.email,
                     password: currentUser.password,
                     phone: phoneController.text.trim(),
                     address: addressController.text.trim(),
                     role: currentUser.role,
                     createdAt: currentUser.createdAt,
                   );
                   
                   final err = await Provider.of<AuthProvider>(context, listen: false).updateProfile(updatedUser);
                   if (context.mounted) {
                      Navigator.pop(context);
                      if (err != null) {
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
                      } else {
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.green));
                      }
                   }
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please login')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditProfileDialog(context, user),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.petalPink,
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(fontSize: 40, color: AppColors.deepRose, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.berryDark),
          ),
          const SizedBox(height: 8),
          Text(
            user.role == 'manager' ? 'Admin' : 'Khách hàng',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedRose),
          ),
          const SizedBox(height: 32),
          _buildInfoTile(Icons.email, 'Email', user.email),
          _buildInfoTile(Icons.phone, 'Số điện thoại', user.phone),
          _buildInfoTile(Icons.location_on, 'Địa chỉ', user.address),
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(Icons.history, color: AppColors.deepRose),
            title: const Text('Lịch sử đơn hàng'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, '/orders');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (context.mounted) {
                 Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.mutedRose),
      title: Text(title, style: const TextStyle(fontSize: 12, color: AppColors.mutedRose)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, color: AppColors.berryDark)),
    );
  }
}
