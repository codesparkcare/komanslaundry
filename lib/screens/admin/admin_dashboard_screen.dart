import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/order_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/coupon_provider.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_coupons_screen.dart';
import 'admin_smtp_settings_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final catalogProvider = Provider.of<CatalogProvider>(context);
    final couponProvider = Provider.of<CouponProvider>(context);

    double totalRevenue = 0.0;
    for (var o in orderProvider.orders) {
      totalRevenue += o.totalAmount;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Row(
          children: const [
            Icon(Icons.admin_panel_settings_rounded, color: AppColors.secondary, size: 24),
            SizedBox(width: 8),
            Text(
              'Admin Panel Dashboard',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overview Statistics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Stat Cards Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard(
                  title: 'Total Revenue',
                  value: '\$${totalRevenue.toStringAsFixed(2)}',
                  icon: Icons.attach_money_rounded,
                  color: Colors.green,
                ),
                _buildStatCard(
                  title: 'Active Orders',
                  value: '${orderProvider.activeOrders.length}',
                  icon: Icons.local_shipping_rounded,
                  color: AppColors.primary,
                ),
                _buildStatCard(
                  title: 'Total Catalog Products',
                  value: '${catalogProvider.products.length}',
                  icon: Icons.dry_cleaning_rounded,
                  color: Colors.purple,
                ),
                _buildStatCard(
                  title: 'Active Coupons',
                  value: '${couponProvider.activeCoupons.length}',
                  icon: Icons.local_offer_rounded,
                  color: AppColors.secondary,
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Admin Management Modules',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Navigation Module Tiles
            _buildAdminTile(
              context,
              title: 'Order Status & SMTP Updates',
              subtitle: 'Check order status, filter, update timeline & trigger SMTP email updates',
              icon: Icons.local_shipping_outlined,
              color: AppColors.primary,
              screen: const AdminOrdersScreen(),
            ),
            const SizedBox(height: 12),
            _buildAdminTile(
              context,
              title: 'Category Manager',
              subtitle: 'Add & manage category items (Mens, Womens, Kids, Bedding, Shoes)',
              icon: Icons.category_outlined,
              color: Colors.purple,
              screen: const AdminCategoriesScreen(),
            ),
            const SizedBox(height: 12),
            _buildAdminTile(
              context,
              title: 'Products & Price Manager',
              subtitle: 'Add clothing items & update prices for Wash & Fold, Iron, Dry Clean',
              icon: Icons.dry_cleaning_outlined,
              color: AppColors.secondary,
              screen: const AdminProductsScreen(),
            ),
            const SizedBox(height: 12),
            _buildAdminTile(
              context,
              title: 'Coupons & Discounts Manager',
              subtitle: 'Create Welcome first-order coupons & discount promo codes',
              icon: Icons.local_offer_outlined,
              color: Colors.orange,
              screen: const AdminCouponsScreen(),
            ),
            const SizedBox(height: 12),
            _buildAdminTile(
              context,
              title: 'SMTP Server Settings',
              subtitle: 'Configure SMTP credentials, sender email & test automated dispatch',
              icon: Icons.mark_email_read_outlined,
              color: Colors.teal,
              screen: const AdminSmtpSettingsScreen(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return Container(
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textMuted),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
        },
      ),
    );
  }
}
