import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/address_model.dart';
import '../models/coupon_model.dart';
import '../constants/app_constants.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  CouponModel? _appliedCoupon;
  
  // Schedule & Location State
  DateTime _pickupDate = DateTime.now().add(const Duration(days: 1));
  String _pickupTimeSlot = AppConstants.timeSlots[1]; // 10:00 AM - 12:00 PM
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 2));
  String _deliveryTimeSlot = AppConstants.timeSlots[2]; // 02:00 PM - 04:00 PM
  
  AddressModel _selectedAddress = AddressModel(
    id: 'addr_1',
    label: 'Home',
    building: 'Apt 4B, Grand Horizon Towers',
    street: '742 Evergreen Terrace',
    area: 'Downtown Core',
    city: 'San Francisco',
    postalCode: '94102',
    phone: '+1 (555) 234-5678',
    latitude: 37.7749,
    longitude: -122.4194,
    isDefault: true,
  );

  String _paymentMethod = 'Cash on Delivery'; // Cash on Delivery, Credit/Debit Card, UPI / Online
  bool _isExpressDelivery = false;
  String _specialInstructions = '';

  List<CartItemModel> get items => _items;
  CouponModel? get appliedCoupon => _appliedCoupon;
  DateTime get pickupDate => _pickupDate;
  String get pickupTimeSlot => _pickupTimeSlot;
  DateTime get deliveryDate => _deliveryDate;
  String get deliveryTimeSlot => _deliveryTimeSlot;
  AddressModel get selectedAddress => _selectedAddress;
  String get paymentMethod => _paymentMethod;
  bool get isExpressDelivery => _isExpressDelivery;
  String get specialInstructions => _specialInstructions;

  int get totalItemCount {
    int count = 0;
    for (var item in _items) {
      count += item.quantity;
    }
    return count;
  }

  double get subtotal {
    double sum = 0.0;
    for (var item in _items) {
      sum += item.totalPrice;
    }
    return sum;
  }

  double get discountAmount {
    if (_appliedCoupon == null) return 0.0;
    return _appliedCoupon!.calculateDiscount(subtotal);
  }

  double get deliveryFee {
    if (subtotal == 0) return 0.0;
    if (subtotal >= AppConstants.minOrderForFreeDelivery && !_isExpressDelivery) {
      return 0.0;
    }
    return _isExpressDelivery ? AppConstants.expressDeliveryFee : AppConstants.standardDeliveryFee;
  }

  double get taxAmount {
    double taxable = subtotal - discountAmount;
    if (taxable < 0) taxable = 0;
    return taxable * AppConstants.taxRate;
  }

  double get totalAmount {
    if (subtotal == 0) return 0.0;
    double total = (subtotal - discountAmount) + taxAmount + deliveryFee;
    return total < 0 ? 0.0 : total;
  }

  int getItemQuantity(String productId, ServiceType serviceType) {
    final idx = _items.indexWhere((i) => i.product.id == productId && i.serviceType == serviceType);
    if (idx != -1) {
      return _items[idx].quantity;
    }
    return 0;
  }

  void addItem(ProductModel product, ServiceType serviceType) {
    final idx = _items.indexWhere((i) => i.product.id == product.id && i.serviceType == serviceType);
    if (idx != -1) {
      _items[idx].quantity++;
    } else {
      _items.add(CartItemModel(product: product, serviceType: serviceType, quantity: 1));
    }
    notifyListeners();
  }

  void removeItem(String productId, ServiceType serviceType) {
    final idx = _items.indexWhere((i) => i.product.id == productId && i.serviceType == serviceType);
    if (idx != -1) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void updateQuantity(String productId, ServiceType serviceType, int newQty) {
    final idx = _items.indexWhere((i) => i.product.id == productId && i.serviceType == serviceType);
    if (idx != -1) {
      if (newQty <= 0) {
        _items.removeAt(idx);
      } else {
        _items[idx].quantity = newQty;
      }
      notifyListeners();
    }
  }

  void applyCoupon(CouponModel coupon) {
    _appliedCoupon = coupon;
    notifyListeners();
  }

  void removeCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }

  void setPickupSchedule(DateTime date, String slot) {
    _pickupDate = date;
    _pickupTimeSlot = slot;
    if (_deliveryDate.isBefore(_pickupDate)) {
      _deliveryDate = _pickupDate.add(const Duration(days: 1));
    }
    notifyListeners();
  }

  void setDeliverySchedule(DateTime date, String slot) {
    _deliveryDate = date;
    _deliveryTimeSlot = slot;
    notifyListeners();
  }

  void setAddress(AddressModel address) {
    _selectedAddress = address;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void setExpressDelivery(bool express) {
    _isExpressDelivery = express;
    notifyListeners();
  }

  void setInstructions(String notes) {
    _specialInstructions = notes;
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _appliedCoupon = null;
    _specialInstructions = '';
    notifyListeners();
  }
}
