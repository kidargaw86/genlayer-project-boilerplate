import 'package:mobile/core/api_client.dart';
import 'package:mobile/core/api_user_messages.dart';
import 'package:mobile/features/dashboard/domain/entities/delivery_address.dart';

class DeliveryAddressesRemoteDataSource {
  DeliveryAddressesRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<DeliveryAddress>> fetchList() async {
    final map = await _api.get(
      '/api/user/delivery-addresses',
      withAuth: true,
    );
    if (map['success'] != true) {
      throw Exception(
        userFacingApiMessage(map['message']?.toString()),
      );
    }
    final raw = map['data'];
    if (raw is! List<dynamic>) {
      return const [];
    }
    return raw
        .map((e) => DeliveryAddress.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DeliveryAddress> create({
    required String label,
    required String addressLine,
    String? city,
    String? phone,
    double? latitude,
    double? longitude,
    bool isDefault = false,
    Map<String, dynamic>? deviceInfo,
  }) async {
    final payload = _addressPayload(
      label: label,
      addressLine: addressLine,
      city: city,
      phone: phone,
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
      deviceInfo: deviceInfo,
    );
    final map = await _api.post(
      '/api/user/delivery-addresses',
      payload,
      withAuth: true,
    );
    if (map['success'] != true) {
      throw _apiException(map);
    }
    final data = map['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected create response.');
    }
    return DeliveryAddress.fromJson(data);
  }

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
  }) async {
    final payload = _addressPayload(
      label: label,
      addressLine: addressLine,
      city: city,
      phone: phone,
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
      deviceInfo: deviceInfo,
    );
    final map = await _api.put(
      '/api/user/delivery-addresses/$id',
      payload,
      withAuth: true,
    );
    if (map['success'] != true) {
      throw _apiException(map);
    }
    final data = map['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected update response.');
    }
    return DeliveryAddress.fromJson(data);
  }

  Future<void> delete({
    required int id,
    required String deleteReason,
    Map<String, dynamic>? deviceInfo,
  }) async {
    final body = <String, dynamic>{
      'delete_reason': deleteReason,
    };
    if (deviceInfo != null && deviceInfo.isNotEmpty) {
      body['device_info'] = deviceInfo;
    }
    final map = await _api.delete(
      '/api/user/delivery-addresses/$id',
      body: body,
      withAuth: true,
    );
    if (map['success'] != true) {
      throw _apiException(map);
    }
  }

  Map<String, dynamic> _addressPayload({
    required String label,
    required String addressLine,
    String? city,
    String? phone,
    double? latitude,
    double? longitude,
    bool? isDefault,
    Map<String, dynamic>? deviceInfo,
  }) {
    final payload = <String, dynamic>{
      'label': label,
      'address_line': addressLine,
    };
    if (city != null && city.trim().isNotEmpty) {
      payload['city'] = city.trim();
    }
    if (phone != null && phone.trim().isNotEmpty) {
      payload['phone'] = phone.trim();
    }
    if (latitude != null && longitude != null) {
      payload['latitude'] = latitude;
      payload['longitude'] = longitude;
    }
    if (isDefault != null) {
      payload['is_default'] = isDefault;
    }
    if (deviceInfo != null && deviceInfo.isNotEmpty) {
      payload['device_info'] = deviceInfo;
    }
    return payload;
  }

  Exception _apiException(Map<String, dynamic> map) {
    final errs = map['errors'];
    if (errs is Map<String, dynamic>) {
      final lines = <String>[];
      for (final entry in errs.entries) {
        final v = entry.value;
        if (v is List) {
          for (final item in v) {
            lines.add('${entry.key}: $item');
          }
        }
      }
      if (lines.isNotEmpty) {
        return Exception(lines.join('\n'));
      }
    }
    return Exception(
      userFacingApiMessage(map['message']?.toString()),
    );
  }
}
