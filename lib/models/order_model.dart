import 'cart_item_model.dart';
import 'address_model.dart';

enum OrderStatus {
  orderPlaced,
  pickedUp,
  inWashing,
  qualityCheck,
  readyForDelivery,
  outForDelivery,
  delivered,
  cancelled
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.orderPlaced:
        return 'Order Placed';
      case OrderStatus.pickedUp:
        return 'Clothes Picked Up';
      case OrderStatus.inWashing:
        return 'In Cleaning / Washing';
      case OrderStatus.qualityCheck:
        return 'Quality Check';
      case OrderStatus.readyForDelivery:
        return 'Ready for Delivery';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.orderPlaced:
        return 1;
      case OrderStatus.pickedUp:
        return 2;
      case OrderStatus.inWashing:
        return 3;
      case OrderStatus.qualityCheck:
        return 4;
      case OrderStatus.readyForDelivery:
        return 5;
      case OrderStatus.outForDelivery:
        return 6;
      case OrderStatus.delivered:
        return 7;
      case OrderStatus.cancelled:
        return 0;
    }
  }
}

class OrderModel {
  final String id;
  final List<CartItemModel> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double deliveryFee;
  final double totalAmount;
  OrderStatus status;
  final DateTime pickupDate;
  final String pickupTimeSlot;
  final DateTime deliveryDate;
  final String deliveryTimeSlot;
  final AddressModel address;
  final String paymentMethod;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final DateTime createdAt;
  final String? appliedCouponCode;
  final String? instructions;

  OrderModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.deliveryFee,
    required this.totalAmount,
    this.status = OrderStatus.orderPlaced,
    required this.pickupDate,
    required this.pickupTimeSlot,
    required this.deliveryDate,
    required this.deliveryTimeSlot,
    required this.address,
    required this.paymentMethod,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.createdAt,
    this.appliedCouponCode,
    this.instructions,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'tax': tax,
        'deliveryFee': deliveryFee,
        'totalAmount': totalAmount,
        'status': status.index,
        'pickupDate': pickupDate.toIso8601String(),
        'pickupTimeSlot': pickupTimeSlot,
        'deliveryDate': deliveryDate.toIso8601String(),
        'deliveryTimeSlot': deliveryTimeSlot,
        'address': address.toJson(),
        'paymentMethod': paymentMethod,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerEmail': customerEmail,
        'createdAt': createdAt.toIso8601String(),
        'appliedCouponCode': appliedCouponCode,
        'instructions': instructions,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'],
        items: (json['items'] as List)
            .map((i) => CartItemModel.fromJson(i))
            .toList(),
        subtotal: (json['subtotal'] as num).toDouble(),
        discount: (json['discount'] as num).toDouble(),
        tax: (json['tax'] as num).toDouble(),
        deliveryFee: (json['deliveryFee'] as num).toDouble(),
        totalAmount: (json['totalAmount'] as num).toDouble(),
        status: OrderStatus.values[json['status']],
        pickupDate: DateTime.parse(json['pickupDate']),
        pickupTimeSlot: json['pickupTimeSlot'],
        deliveryDate: DateTime.parse(json['deliveryDate']),
        deliveryTimeSlot: json['deliveryTimeSlot'],
        address: AddressModel.fromJson(json['address']),
        paymentMethod: json['paymentMethod'],
        customerName: json['customerName'] ?? '',
        customerPhone: json['customerPhone'] ?? '',
        customerEmail: json['customerEmail'] ?? '',
        createdAt: DateTime.parse(json['createdAt']),
        appliedCouponCode: json['appliedCouponCode'],
        instructions: json['instructions'],
      );
}
