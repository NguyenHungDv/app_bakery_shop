import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.check_circle, size: 100, color: Color(0xFF3BB87A)),
              const SizedBox(height: 24),
              Text(
                'Đặt hàng thành công!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: const Color(0xFF1A5C3A),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Cảm ơn bạn đã mua sắm tại Rose Macaron. Đơn hàng của bạn đang được xử lý.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedRose, fontSize: 16),
              ),
              const SizedBox(height: 48),
              CustomButton(
                text: 'Xem đơn hàng',
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/orders');
                },
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'Về trang chủ',
                isPrimary: false,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
