import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/models/product_model.dart';
import 'package:laundry_app/models/coupon_model.dart';
import 'package:laundry_app/providers/catalog_provider.dart';
import 'package:laundry_app/providers/coupon_provider.dart';
import 'package:laundry_app/providers/cart_provider.dart';

void main() {
  group('Laundry App Unit & Provider Tests', () {
    test('CatalogProvider initializes seed categories & products', () {
      final catalog = CatalogProvider();
      expect(catalog.categories.isNotEmpty, isTrue);
      expect(catalog.products.isNotEmpty, isTrue);
      expect(catalog.categories.first.id, equals('mens'));
    });

    test('Coupon validation logic', () {
      final couponProvider = CouponProvider();
      final coupon = couponProvider.getCouponByCode('WELCOME100');
      expect(coupon, isNotNull);
      expect(coupon!.discountValue, equals(10.0));
      
      // Calculate discount for $30 subtotal
      final discount = coupon.calculateDiscount(30.0);
      expect(discount, equals(10.0));
    });

    test('CartProvider price calculation', () {
      final cart = CartProvider();
      final product = ProductModel(
        id: 'test_1',
        title: 'Shirt',
        categoryId: 'mens',
        imageUrl: '',
        washFoldPrice: 2.0,
        washIronPrice: 3.0,
        steamIronPrice: 1.5,
        dryCleanPrice: 5.0,
      );

      cart.addItem(product, ServiceType.washIron);
      expect(cart.totalItemCount, equals(1));
      expect(cart.subtotal, equals(3.0));

      cart.addItem(product, ServiceType.washIron);
      expect(cart.totalItemCount, equals(2));
      expect(cart.subtotal, equals(6.0));
    });
  });
}
