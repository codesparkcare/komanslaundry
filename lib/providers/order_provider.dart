import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/address_model.dart';
import '../models/notification_model.dart';
import 'smtp_provider.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];
  final List<NotificationModel> _notifications = [];

  OrderProvider() {
    _initSeedOrders();
  }

  List<OrderModel> get orders => _orders;
  List<NotificationModel> get notifications => _notifications;

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  List<OrderModel> get activeOrders => _orders
      .where((o) => o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled)
      .toList();

  List<OrderModel> get completedOrders => _orders
      .where((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.cancelled)
      .toList();

  OrderModel? getOrderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<OrderModel> placeOrder({
    required List<CartItemModel> items,
    required double subtotal,
    required double discount,
    required double tax,
    required double deliveryFee,
    required double totalAmount,
    required DateTime pickupDate,
    required String pickupTimeSlot,
    required DateTime deliveryDate,
    required String deliveryTimeSlot,
    required AddressModel address,
    required String paymentMethod,
    required String customerName,
    required String customerPhone,
    required String customerEmail,
    String? appliedCouponCode,
    String? instructions,
    SmtpProvider? smtpProvider,
  }) async {
    final orderId = 'FF${(100000 + _orders.length + 1)}';

    final order = OrderModel(
      id: orderId,
      items: List.from(items),
      subtotal: subtotal,
      discount: discount,
      tax: tax,
      deliveryFee: deliveryFee,
      totalAmount: totalAmount,
      status: OrderStatus.orderPlaced,
      pickupDate: pickupDate,
      pickupTimeSlot: pickupTimeSlot,
      deliveryDate: deliveryDate,
      deliveryTimeSlot: deliveryTimeSlot,
      address: address,
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      createdAt: DateTime.now(),
      appliedCouponCode: appliedCouponCode,
      instructions: instructions,
    );

    _orders.insert(0, order);

    // Create Notification
    _addNotification(NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Order Placed Successfully! 🎉',
      message: 'Order #$orderId has been scheduled for pickup on ${pickupDate.day}/${pickupDate.month} ($pickupTimeSlot).',
      timestamp: DateTime.now(),
      orderId: orderId,
      iconType: 'order_success',
    ));

    // Trigger SMTP Email
    if (smtpProvider != null && customerEmail.isNotEmpty) {
      smtpProvider.sendOrderStatusEmail(
        recipientEmail: customerEmail,
        customerName: customerName,
        orderId: orderId,
        status: OrderStatus.orderPlaced,
        totalAmount: totalAmount.toStringAsFixed(2),
        pickupSlot: '${pickupDate.day}/${pickupDate.month}/${pickupDate.year} ($pickupTimeSlot)',
        deliverySlot: '${deliveryDate.day}/${deliveryDate.month}/${deliveryDate.year} ($deliveryTimeSlot)',
      );
    }

    notifyListeners();
    return order;
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus, {SmtpProvider? smtpProvider}) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      _orders[idx].status = newStatus;

      // Add Notification
      _addNotification(NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Order Status Update 🧺',
        message: 'Order #$orderId is now: ${newStatus.displayName}',
        timestamp: DateTime.now(),
        orderId: orderId,
        iconType: 'order_update',
      ));

      // Dispatch SMTP Email Notification
      if (smtpProvider != null) {
        final order = _orders[idx];
        smtpProvider.sendOrderStatusEmail(
          recipientEmail: order.customerEmail.isNotEmpty ? order.customerEmail : 'customer@example.com',
          customerName: order.customerName.isNotEmpty ? order.customerName : 'Valued Customer',
          orderId: order.id,
          status: newStatus,
          totalAmount: order.totalAmount.toStringAsFixed(2),
          pickupSlot: '${order.pickupDate.day}/${order.pickupDate.month} (${order.pickupTimeSlot})',
          deliverySlot: '${order.deliveryDate.day}/${order.deliveryDate.month} (${order.deliveryTimeSlot})',
        );
      }

      notifyListeners();
    }
  }

  void markNotificationAsRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void clearAllNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  void _addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
  }

  void _initSeedOrders() {
    final now = DateTime.now();

    // Notification seeds
    _notifications.addAll([
      NotificationModel(
        id: 'n1',
        title: 'Welcome to Komans Laundry! 🧼',
        message: 'Use coupon code WELCOME100 for \$10 OFF on your first laundry order.',
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: false,
        orderId: '',
        iconType: 'promo',
      ),
      NotificationModel(
        id: 'n2',
        title: 'Order #FF100001 Status Update',
        message: 'Your laundry has been washed, dried, and is out for delivery!',
        timestamp: now.subtract(const Duration(hours: 5)),
        isRead: true,
        orderId: 'FF100001',
        iconType: 'delivery',
      ),
    ]);
  }
}
