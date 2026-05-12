/// Saved delivery location returned by `/api/user/delivery-addresses`.
class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.addressLine,
    this.latitude,
    this.longitude,
    required this.isDefault,
    this.createdAt,
  });

  final int id;
  final String label;
  final String addressLine;
  final double? latitude;
  final double? longitude;
  final bool isDefault;
  final DateTime? createdAt;

  static double? _doubleFromJson(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  static DateTime? _dateFromJson(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      id: (json['id'] as num).toInt(),
      label: json['label'] as String,
      addressLine: json['address_line'] as String,
      latitude: _doubleFromJson(json['latitude']),
      longitude: _doubleFromJson(json['longitude']),
      isDefault: json['is_default'] == true,
      createdAt: _dateFromJson(json['created_at']),
    );
  }

  /// Multi-line friendly subtitle (street / building line).
  String get cardSubtitle => addressLine.trim();

  /// Short line for the home header (label · street).
  String get headerDisplayLine => '$label · ${addressLine.trim()}';
}
