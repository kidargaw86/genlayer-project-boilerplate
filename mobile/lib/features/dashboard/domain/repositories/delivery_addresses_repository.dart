import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';

abstract class DeliveryAddressesRepository {
  Future<List<DeliveryAddress>> list();

  Future<DeliveryAddress> create({
    required String label,
    required String addressLine,
    String? city,
    String? phone,
    double? latitude,
    double? longitude,
    bool isDefault,
    Map<String, dynamic>? deviceInfo,
  });

  Future<DeliveryAddress> update({
    required int id,
    required String label,
    required String addressLine,
    String? city,
    String? phone,
    double? latitude,
    double? longitude,
    bool? isDefault,
    Map<String, dynamic>? deviceInfo,
  });

  Future<void> delete({
    required int id,
    required String deleteReason,
    Map<String, dynamic>? deviceInfo,
  });
}
