import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';
import 'package:mobile/features/dashboard/domain/repositories/delivery_addresses_repository.dart';

class FetchDeliveryAddressesUseCase {
  FetchDeliveryAddressesUseCase(this._repo);

  final DeliveryAddressesRepository _repo;

  Future<List<DeliveryAddress>> call() => _repo.list();
}
