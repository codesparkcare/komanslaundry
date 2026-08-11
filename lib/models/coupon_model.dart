class CouponModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final double discountValue; // Amount or percentage
  final bool isPercentage;
  final double minOrderValue;
  final double maxDiscountAmount;
  final bool isFirstOrderOnly;
  final DateTime expiryDate;
  final bool isActive;

  CouponModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountValue,
    required this.isPercentage,
    this.minOrderValue = 0.0,
    this.maxDiscountAmount = 100.0,
    this.isFirstOrderOnly = false,
    required this.expiryDate,
    this.isActive = true,
  });

  double calculateDiscount(double subtotal) {
    if (subtotal < minOrderValue) return 0.0;

    if (isPercentage) {
      double calculated = subtotal * (discountValue / 100.0);
      return calculated > maxDiscountAmount ? maxDiscountAmount : calculated;
    } else {
      return discountValue > subtotal ? subtotal : discountValue;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'description': description,
        'discountValue': discountValue,
        'isPercentage': isPercentage,
        'minOrderValue': minOrderValue,
        'maxDiscountAmount': maxDiscountAmount,
        'isFirstOrderOnly': isFirstOrderOnly,
        'expiryDate': expiryDate.toIso8601String(),
        'isActive': isActive,
      };

  factory CouponModel.fromJson(Map<String, dynamic> json) => CouponModel(
        id: json['id'],
        code: json['code'],
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        discountValue: (json['discountValue'] as num).toDouble(),
        isPercentage: json['isPercentage'] ?? false,
        minOrderValue: (json['minOrderValue'] as num?)?.toDouble() ?? 0.0,
        maxDiscountAmount: (json['maxDiscountAmount'] as num?)?.toDouble() ?? 100.0,
        isFirstOrderOnly: json['isFirstOrderOnly'] ?? false,
        expiryDate: DateTime.parse(json['expiryDate']),
        isActive: json['isActive'] ?? true,
      );
}
