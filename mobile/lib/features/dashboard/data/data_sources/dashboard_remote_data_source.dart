import 'package:mobile/core/api_client.dart';

/// Remote reads for the dashboard feature (health, future widgets, etc.).
class DashboardRemoteDataSource {
  DashboardRemoteDataSource(this._api);

  final ApiClient _api;

  /// Returns API `message` when reachable; `null` when the request fails.
  Future<String?> fetchHealthMessage() async {
    try {
      final map = await _api.get('/api/health');
      if (map['success'] == true) {
        return map['message']?.toString();
      }
      return map['message']?.toString();
    } catch (_) {
      return null;
    }
  }
}
