import 'package:mobile/features/dashboard/data/data_sources/delivery_addresses_remote_data_source.dart';
import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';
import 'package:mobile/features/dashboard/domain/repositories/delivery_addresses_repository.dart';

class DeliveryAddressesRepositoryImpl implements DeliveryAddressesRepository {
  DeliveryAddressesRepositoryImpl(this._remote);

  final DeliveryAddressesRemoteDataSource _remote;

  @override
  Future<List<DeliveryAddress>> list() => _remote.fetchList();

  @override
  Future<DeliveryAddress> create({
    required String label,
    required String addressLine,
    String? city,
    String? phone,
    double? latitude,
    double? longitude,
    bool isDefault = false,
    Map<String, dynamic>? deviceInfo,
  }) {
    return _remote.create(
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

  @override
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
  }) {
    return _remote.update(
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

  @override
  Future<void> delete({
    required int id,
    required String deleteReason,
    Map<String, dynamic>? deviceInfo,
  }) {
    return _remote.delete(
      id: id,
      deleteReason: deleteReason,
      deviceInfo: deviceInfo,
    );
  }
}
