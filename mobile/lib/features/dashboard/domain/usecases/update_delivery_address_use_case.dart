import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';
import 'package:mobile/features/dashboard/domain/repositories/delivery_addresses_repository.dart';

class UpdateDeliveryAddressUseCase {
  UpdateDeliveryAddressUseCase(this._repo);

  final DeliveryAddressesRepository _repo;

  Future<DeliveryAddress> call({
    required int id,
    required String label,
    required String addressLine,
    String? city,
    String? phone,
    double? latitude,
    double? longitude,
    bool? isDefault,
    Map<String, dynamic>? deviceInfo,
  }) {
    return _repo.update(
      id: id,
      label: label,
      addressLine: addressLine,
      city: city,
      phone: phone,
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
      deviceInfo: deviceInfo,
    );
  }
}
