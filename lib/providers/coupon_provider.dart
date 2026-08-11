import 'package:flutter/material.dart';
import '../models/coupon_model.dart';

class CouponProvider extends ChangeNotifier {
  List<CouponModel> _coupons = [];

  CouponProvider() {
    _initSeedCoupons();
  }

  List<CouponModel> get coupons => _coupons;
  List<CouponModel> get activeCoupons => _coupons.where((c) => c.isActive).toList();

  CouponModel? getCouponByCode(String code) {
    try {
      return _coupons.firstWhere(
        (c) => c.code.trim().toUpperCase() == code.trim().toUpperCase() && c.isActive,
      );
    } catch (_) {
      return null;
    }
  }

  String? validateCoupon(String code, double subtotal, bool isFirstOrder) {
    final coupon = getCouponByCode(code);
    if (coupon == null) {
      return 'Invalid coupon code. Please check and try again.';
    }
    if (coupon.isFirstOrderOnly && !isFirstOrder) {
      return 'This promo code is valid for first-time orders only.';
    }
    if (subtotal < coupon.minOrderValue) {
      return 'Minimum order amount of \$${coupon.minOrderValue.toStringAsFixed(2)} required for this coupon.';
    }
    if (DateTime.now().isAfter(coupon.expiryDate)) {
      return 'This coupon has expired.';
    }
    return null; // Valid
  }

  // Admin Actions
  void addCoupon(CouponModel coupon) {
    _coupons.add(coupon);
    notifyListeners();
  }

  void toggleCouponStatus(String id) {
    final idx = _coupons.indexWhere((c) => c.id == id);
    if (idx != -1) {
      final old = _coupons[idx];
      _coupons[idx] = CouponModel(
        id: old.id,
        code: old.code,
        title: old.title,
        description: old.description,
        discountValue: old.discountValue,
        isPercentage: old.isPercentage,
        minOrderValue: old.minOrderValue,
        maxDiscountAmount: old.maxDiscountAmount,
        isFirstOrderOnly: old.isFirstOrderOnly,
        expiryDate: old.expiryDate,
        isActive: !old.isActive,
      );
      notifyListeners();
    }
  }

  void deleteCoupon(String id) {
    _coupons.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void _initSeedCoupons() {
    _coupons = [
      CouponModel(
        id: 'cp_welcome',
        code: 'WELCOME100',
        title: 'First Order Special',
        description: 'Get \$10 OFF on your first laundry order!',
        discountValue: 10.0,
        isPercentage: false,
        minOrderValue: 20.0,
        isFirstOrderOnly: true,
        expiryDate: DateTime.now().add(const Duration(days: 90)),
        isActive: true,
      ),
      CouponModel(
        id: 'cp_summer20',
        code: 'LAUNDRY20',
        title: '20% Mega Savings',
        description: 'Save 20% on all dry cleaning and wash services.',
        discountValue: 20.0,
        isPercentage: true,
        minOrderValue: 25.0,
        maxDiscountAmount: 30.0,
        isFirstOrderOnly: false,
        expiryDate: DateTime.now().add(const Duration(days: 30)),
        isActive: true,
      ),
      CouponModel(
        id: 'cp_express5',
        code: 'EXPRESS5',
        title: 'Express Cleaning Discount',
        description: 'Flat \$5 OFF on express 24h pickup and delivery.',
        discountValue: 5.0,
        isPercentage: false,
        minOrderValue: 30.0,
        isFirstOrderOnly: false,
        expiryDate: DateTime.now().add(const Duration(days: 60)),
        isActive: true,
      ),
    ];
  }
}
