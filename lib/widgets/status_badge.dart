import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status) {
      case OrderStatus.orderPlaced:
        bg = AppColors.info.withOpacity(0.12);
        fg = AppColors.info;
        break;
      case OrderStatus.pickedUp:
        bg = Colors.purple.withOpacity(0.12);
        fg = Colors.purple;
        break;
      case OrderStatus.inWashing:
        bg = Colors.blue.withOpacity(0.12);
        fg = Colors.blue;
        break;
      case OrderStatus.qualityCheck:
        bg = Colors.indigo.withOpacity(0.12);
        fg = Colors.indigo;
        break;
      case OrderStatus.readyForDelivery:
        bg = Colors.teal.withOpacity(0.12);
        fg = Colors.teal;
        break;
      case OrderStatus.outForDelivery:
        bg = AppColors.warning.withOpacity(0.12);
        fg = AppColors.warning;
        break;
      case OrderStatus.delivered:
        bg = AppColors.success.withOpacity(0.12);
        fg = AppColors.success;
        break;
      case OrderStatus.cancelled:
        bg = AppColors.error.withOpacity(0.12);
        fg = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
