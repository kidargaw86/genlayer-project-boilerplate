import 'package:mobile/features/dashboard/data/data_sources/dashboard_remote_data_source.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._remote);

  final DashboardRemoteDataSource _remote;

  @override
  Future<DashboardSummary> loadSummary() async {
    final health = await _remote.fetchHealthMessage();
    return DashboardSummary(
      headline: 'Welcome to Genbo',
      apiStatusMessage: health,
    );
  }
}
