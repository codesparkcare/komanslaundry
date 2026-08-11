enum ServiceType { washFold, washIron, steamIron, dryClean }

extension ServiceTypeExtension on ServiceType {
  String get displayName {
    switch (this) {
      case ServiceType.washFold:
        return 'Wash & Fold';
      case ServiceType.washIron:
        return 'Wash & Iron';
      case ServiceType.steamIron:
        return 'Steam Iron';
      case ServiceType.dryClean:
        return 'Dry Clean';
    }
  }

  String get shortCode {
    switch (this) {
      case ServiceType.washFold:
        return 'WF';
      case ServiceType.washIron:
        return 'WI';
      case ServiceType.steamIron:
        return 'SI';
      case ServiceType.dryClean:
        return 'DC';
    }
  }
}

class ProductModel {
  final String id;
  final String title;
  final String categoryId;
  final String imageUrl;
  final double washFoldPrice;
  final double washIronPrice;
  final double steamIronPrice;
  final double dryCleanPrice;
  final String description;
  final bool isPopular;

  ProductModel({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.imageUrl,
    required this.washFoldPrice,
    required this.washIronPrice,
    required this.steamIronPrice,
    required this.dryCleanPrice,
    this.description = '',
    this.isPopular = false,
  });

  double getPriceForService(ServiceType serviceType) {
    switch (serviceType) {
      case ServiceType.washFold:
        return washFoldPrice;
      case ServiceType.washIron:
        return washIronPrice;
      case ServiceType.steamIron:
        return steamIronPrice;
      case ServiceType.dryClean:
        return dryCleanPrice;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'washFoldPrice': washFoldPrice,
        'washIronPrice': washIronPrice,
        'steamIronPrice': steamIronPrice,
        'dryCleanPrice': dryCleanPrice,
        'description': description,
        'isPopular': isPopular,
      };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'],
        title: json['title'],
        categoryId: json['categoryId'],
        imageUrl: json['imageUrl'] ?? '',
        washFoldPrice: (json['washFoldPrice'] as num).toDouble(),
        washIronPrice: (json['washIronPrice'] as num).toDouble(),
        steamIronPrice: (json['steamIronPrice'] as num).toDouble(),
        dryCleanPrice: (json['dryCleanPrice'] as num).toDouble(),
        description: json['description'] ?? '',
        isPopular: json['isPopular'] ?? false,
      );
}
