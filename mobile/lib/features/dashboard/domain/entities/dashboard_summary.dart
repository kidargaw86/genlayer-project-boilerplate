/// Lightweight dashboard payload (API health + copy for the home surface).
class DashboardSummary {
  const DashboardSummary({
    required this.headline,
    this.apiStatusMessage,
  });

  final String headline;
  final String? apiStatusMessage;
}
