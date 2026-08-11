class AddressModel {
  final String id;
  final String label; // Home, Office, Other
  final String building;
  final String street;
  final String area;
  final String city;
  final String postalCode;
  final String phone;
  final double latitude;
  final double longitude;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.label,
    required this.building,
    required this.street,
    required this.area,
    required this.city,
    required this.postalCode,
    required this.phone,
    this.latitude = 37.7749,
    this.longitude = -122.4194,
    this.isDefault = false,
  });

  String get fullAddress => '$building, $street, $area, $city $postalCode';

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'building': building,
        'street': street,
        'area': area,
        'city': city,
        'postalCode': postalCode,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
        'isDefault': isDefault,
      };

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
        id: json['id'],
        label: json['label'],
        building: json['building'] ?? '',
        street: json['street'] ?? '',
        area: json['area'] ?? '',
        city: json['city'] ?? '',
        postalCode: json['postalCode'] ?? '',
        phone: json['phone'] ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 37.7749,
        longitude: (json['longitude'] as num?)?.toDouble() ?? -122.4194,
        isDefault: json['isDefault'] ?? false,
      );
}
