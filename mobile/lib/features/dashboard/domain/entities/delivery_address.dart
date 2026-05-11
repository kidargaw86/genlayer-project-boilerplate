/// Saved delivery location returned by `/api/user/delivery-addresses`.
class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.addressLine,
    this.city,
    this.phone,
    this.latitude,
    this.longitude,
    required this.isDefault,
    this.createdAt,
  });

  final int id;
  final String label;
  final String addressLine;
  final String? city;
  final String? phone;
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
      city: json['city'] as String?,
      phone: json['phone'] as String?,
      latitude: _doubleFromJson(json['latitude']),
      longitude: _doubleFromJson(json['longitude']),
      isDefault: json['is_default'] == true,
      createdAt: _dateFromJson(json['created_at']),
    );
  }

  /// Multi-line friendly subtitle (street + locality).
  String get cardSubtitle {
    final parts = <String>[addressLine.trim()];
    final c = city?.trim();
    if (c != null && c.isNotEmpty) {
      parts.add(c);
    }
    return parts.join(', ');
  }

  /// Short line for the home header (label · place).
  String get headerDisplayLine {
    final place = (city != null && city!.trim().isNotEmpty)
        ? city!.trim()
        : addressLine.trim();
    return '$label · $place';
  }
}
