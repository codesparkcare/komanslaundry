import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/coupon_model.dart';
import '../../providers/coupon_provider.dart';

class AdminCouponsScreen extends StatelessWidget {
  const AdminCouponsScreen({super.key});

  void _showAddCouponDialog(BuildContext context) {
    final couponProvider = Provider.of<CouponProvider>(context, listen: false);

    final codeController = TextEditingController(text: 'FIRST50');
    final titleController = TextEditingController(text: 'First Order Special');
    final descController = TextEditingController(text: 'Get 50% OFF on your first laundry order!');
    final valController = TextEditingController(text: '50');
    final minOrderController = TextEditingController(text: '20');

    bool isPercentage = true;
    bool isFirstOrderOnly = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Create Discount Promo Coupon'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: 'Coupon Code (e.g. WELCOME100)'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title Banner'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(labelText: 'Short Description'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: valController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: isPercentage ? 'Discount (%)' : 'Flat Amount (\$)'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: minOrderController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Min Order (\$)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      title: const Text('Percentage Discount (%)'),
                      subtitle: Text(isPercentage ? 'Percentage mode' : 'Flat dollar mode'),
                      value: isPercentage,
                      onChanged: (val) => setModalState(() => isPercentage = val ?? true),
                    ),
                    CheckboxListTile(
                      title: const Text('First Order Only (Welcome Coupon)'),
                      subtitle: const Text('Valid for first-time customers only'),
                      value: isFirstOrderOnly,
                      onChanged: (val) => setModalState(() => isFirstOrderOnly = val ?? false),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    final code = codeController.text.trim().toUpperCase();
                    if (code.isEmpty) return;

                    final cp = CouponModel(
                      id: 'cp_${DateTime.now().millisecondsSinceEpoch}',
                      code: code,
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      discountValue: double.tryParse(valController.text.trim()) ?? 10.0,
                      isPercentage: isPercentage,
                      minOrderValue: double.tryParse(minOrderController.text.trim()) ?? 0.0,
                      isFirstOrderOnly: isFirstOrderOnly,
                      expiryDate: DateTime.now().add(const Duration(days: 60)),
                      isActive: true,
                    );

                    couponProvider.addCoupon(cp);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Coupon "$code" created!'), backgroundColor: AppColors.success),
                    );
                  },
                  child: const Text('Create Coupon'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final couponProvider = Provider.of<CouponProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Coupons & Discount Manager',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCouponDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Create Coupon', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: couponProvider.coupons.length,
        itemBuilder: (context, index) {
          final cp = couponProvider.coupons[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: cp.isActive ? AppColors.primary.withOpacity(0.3) : Colors.grey.shade300,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cp.isFirstOrderOnly ? Colors.purple.withOpacity(0.12) : AppColors.secondary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    cp.isFirstOrderOnly ? Icons.stars_rounded : Icons.local_offer_rounded,
                    color: cp.isFirstOrderOnly ? Colors.purple : AppColors.secondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(cp.code, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primary)),
                          if (cp.isFirstOrderOnly) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.purple.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                              child: const Text('WELCOME', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.purple)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(cp.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        'Discount: ${cp.isPercentage ? "${cp.discountValue}%" : "\$${cp.discountValue}"} | Min Order: \$${cp.minOrderValue} | Exp: ${DateFormat("dd MMM yyyy").format(cp.expiryDate)}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: cp.isActive,
                  activeColor: AppColors.primary,
                  onChanged: (_) => couponProvider.toggleCouponStatus(cp.id),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                  onPressed: () => couponProvider.deleteCoupon(cp.id),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
