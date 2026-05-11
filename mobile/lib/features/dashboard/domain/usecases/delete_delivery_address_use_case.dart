import 'package:mobile/features/dashboard/domain/repositories/delivery_addresses_repository.dart';

class DeleteDeliveryAddressUseCase {
  DeleteDeliveryAddressUseCase(this._repo);

  final DeliveryAddressesRepository _repo;

  Future<void> call({
    required int id,
    required String deleteReason,
    Map<String, dynamic>? deviceInfo,
  }) {
    return _repo.delete(
      id: id,
      deleteReason: deleteReason,
      deviceInfo: deviceInfo,
    );
  }
}
