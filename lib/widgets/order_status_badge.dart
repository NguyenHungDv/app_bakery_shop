import 'package:flutter/material.dart';
import '../utils/constants.dart';

class OrderStatusBadge extends StatelessWidget {
  final String status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String displayStatus;

    switch (status) {
      case 'Pending':
        bgColor = AppColors.statusPendingBg;
        textColor = AppColors.statusPendingText;
        displayStatus = 'Chờ xác nhận';
        break;
      case 'Confirmed':
        bgColor = AppColors.statusConfirmedBg;
        textColor = AppColors.statusConfirmedText;
        displayStatus = 'Đã xác nhận';
        break;
      case 'Preparing':
        bgColor = AppColors.statusPreparingBg;
        textColor = AppColors.statusPreparingText;
        displayStatus = 'Đang chuẩn bị';
        break;
      case 'Shipping':
        bgColor = AppColors.statusShippingBg;
        textColor = AppColors.statusShippingText;
        displayStatus = 'Đang giao';
        break;
      case 'Completed':
        bgColor = AppColors.statusCompletedBg;
        textColor = AppColors.statusCompletedText;
        displayStatus = 'Hoàn thành';
        break;
      case 'Cancelled':
      default:
        bgColor = AppColors.statusCancelledBg;
        textColor = AppColors.statusCancelledText;
        displayStatus = 'Đã hủy';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor, width: 1),
      ),
      child: Text(
        displayStatus,
        style: TextStyle(
          color: textColor,
          fontFamily: 'Nunito',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
