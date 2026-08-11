import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  final ServiceType serviceType;
  int quantity;

  CartItemModel({
    required this.product,
    required this.serviceType,
    this.quantity = 1,
  });

  double get unitPrice => product.getPriceForService(serviceType);
  double get totalPrice => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'serviceType': serviceType.index,
        'quantity': quantity,
      };

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
        product: ProductModel.fromJson(json['product']),
        serviceType: ServiceType.values[json['serviceType']],
        quantity: json['quantity'],
      );
}
