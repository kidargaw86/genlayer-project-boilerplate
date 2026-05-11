import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/features/dashboard/data/data_sources/dashboard_remote_data_source.dart';
import 'package:mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mobile/features/dashboard/domain/usecases/load_dashboard_summary_use_case.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._loadSummary)
      : super(const DashboardState.initial());

  final LoadDashboardSummaryUseCase _loadSummary;

  factory DashboardCubit.create() {
    final api = ApiClient();
    final remote = DashboardRemoteDataSource(api);
    final DashboardRepository repo = DashboardRepositoryImpl(remote);
    final useCase = LoadDashboardSummaryUseCase(repo);
    return DashboardCubit(useCase);
  }

  Future<void> load() async {
    emit(const DashboardState.loading());
    try {
      final summary = await _loadSummary();
      emit(DashboardState.loaded(summary));
    } catch (e) {
      emit(DashboardState.error(e.toString()));
    }
  }
}
