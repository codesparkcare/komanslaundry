import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/smtp_provider.dart';
import '../../widgets/custom_button.dart';

class OrderSummaryScreen extends StatefulWidget {
  final Function(String orderId) onOrderPlacedSuccess;

  const OrderSummaryScreen({super.key, required this.onOrderPlacedSuccess});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  final TextEditingController _instructionsController = TextEditingController();
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  void _handlePlaceOrder() async {
    setState(() {
      _isPlacingOrder = true;
    });

    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final smtpProvider = Provider.of<SmtpProvider>(context, listen: false);

    final order = await orderProvider.placeOrder(
      items: cart.items,
      subtotal: cart.subtotal,
      discount: cart.discountAmount,
      tax: cart.taxAmount,
      deliveryFee: cart.deliveryFee,
      totalAmount: cart.totalAmount,
      pickupDate: cart.pickupDate,
      pickupTimeSlot: cart.pickupTimeSlot,
      deliveryDate: cart.deliveryDate,
      deliveryTimeSlot: cart.deliveryTimeSlot,
      address: cart.selectedAddress,
      paymentMethod: cart.paymentMethod,
      customerName: auth.isGuest ? 'Guest Customer' : auth.userName,
      customerPhone: auth.phoneNumber.isNotEmpty ? auth.phoneNumber : cart.selectedAddress.phone,
      customerEmail: auth.userEmail,
      appliedCouponCode: cart.appliedCoupon?.code,
      instructions: _instructionsController.text.trim(),
      smtpProvider: smtpProvider,
    );

    // Clear Cart after placing order
    cart.clearCart();

    setState(() {
      _isPlacingOrder = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order #${order.id} Placed! Confirmation email dispatched.'),
          backgroundColor: AppColors.success,
        ),
      );
      widget.onOrderPlacedSuccess(order.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Final Order Review & Checkout',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pick Up Location Card
            _buildSectionCard(
              title: 'Pick-Up Location (GPS Pin)',
              icon: Icons.location_on_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          cart.selectedAddress.label.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Text(
                        cart.selectedAddress.phone,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cart.selectedAddress.fullAddress,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Schedule Timing Card
            _buildSectionCard(
              title: 'Pick-Up & Delivery Schedule',
              icon: Icons.access_time_rounded,
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.outbox_rounded, color: AppColors.secondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pick-Up Schedule', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            Text(
                              '${DateFormat('EEE, dd MMM yyyy').format(cart.pickupDate)} (${cart.pickupTimeSlot})',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.move_to_inbox_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Delivery Schedule', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            Text(
                              '${DateFormat('EEE, dd MMM yyyy').format(cart.deliveryDate)} (${cart.deliveryTimeSlot})',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Payment Options Selector
            _buildSectionCard(
              title: 'Select Payment Method',
              icon: Icons.payment_rounded,
              child: Column(
                children: [
                  'Cash on Delivery',
                  'Online UPI / NetBanking',
                  'Credit / Debit Card',
                ].map((method) {
                  final isSelected = cart.paymentMethod == method;
                  return RadioListTile<String>(
                    title: Text(
                      method,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    value: method,
                    groupValue: cart.paymentMethod,
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      if (val != null) cart.setPaymentMethod(val);
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // Special Instructions
            _buildSectionCard(
              title: 'Special Washing Instructions',
              icon: Icons.edit_note_rounded,
              child: TextField(
                controller: _instructionsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'e.g. Please use gentle detergent for silk shirt, handle jacket with care...',
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Final Bill Summary Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${cart.totalItemCount} Items Total', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      Text('\$${cart.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (cart.discountAmount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Discount Savings', style: TextStyle(fontSize: 13, color: AppColors.success)),
                        Text('-\$${cart.discountAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.success)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Delivery Fee', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      Text(cart.deliveryFee == 0 ? 'FREE' : '\$${cart.deliveryFee.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Amount Payable', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(
                        '\$${cart.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            CustomButton(
              text: 'Confirm & Place Laundry Order',
              icon: Icons.check_circle_rounded,
              isLoading: _isPlacingOrder,
              onPressed: _handlePlaceOrder,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
