import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_summary.dart';

part 'dashboard_state.freezed.dart';

@freezed
class DashboardState with _$DashboardState {
  const factory DashboardState.initial() = _Initial;
  const factory DashboardState.loading() = _Loading;
  const factory DashboardState.loaded(DashboardSummary summary) = _Loaded;
  const factory DashboardState.error(String message) = _Error;
}
