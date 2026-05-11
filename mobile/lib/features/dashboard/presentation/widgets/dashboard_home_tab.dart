import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/features/dashboard/data/local/dashboard_home_local_store.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/dashboard/presentation/screens/delivery_addresses_screen.dart';
import 'package:mobile/features/dashboard/presentation/widgets/dashboard_home_delivery_header.dart';

class DashboardHomeTab extends StatefulWidget {
  const DashboardHomeTab({super.key});

  @override
  State<DashboardHomeTab> createState() => _DashboardHomeTabState();
}

class _DashboardHomeTabState extends State<DashboardHomeTab> {
  final _local = DashboardHomeLocalStore();
  String? _locationName;
  int _unreadNotifications = 0;

  @override
  void initState() {
    super.initState();
    _reloadLocal();
  }

  Future<void> _reloadLocal() async {
    final loc = await _local.getDeliveryLocation();
    final unread = await _local.getUnreadNotificationCount();
    if (!mounted) return;
    setState(() {
      _locationName = loc;
      _unreadNotifications = unread;
    });
  }

  Future<void> _onLocationTap() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DeliveryAddressesScreen(
          onPickForDelivery: (addr) async {
            await _local.setDeliveryLocation(addr.headerDisplayLine);
          },
        ),
      ),
    );
    if (!mounted) return;
    await _reloadLocal();
  }

  Future<void> _onSearchTap() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Search is coming soon.'),
      ),
    );
  }

  Future<void> _onNotificationTap() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Notifications',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                _unreadNotifications > 0
                    ? 'You have $_unreadNotifications unread. '
                        'Mark all as read?'
                    : 'You have no unread notifications.',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              if (_unreadNotifications > 0) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    await _local.setUnreadNotificationCount(0);
                    if (ctx.mounted) Navigator.pop(ctx);
                    await _reloadLocal();
                  },
                  child: const Text('Mark all read'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: GenboColors.label,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardHomeDeliveryHeader(
          locationName: _locationName,
          unreadNotificationCount: _unreadNotifications,
          onLocationTap: _onLocationTap,
          onSearchTap: _onSearchTap,
          onNotificationTap: _onNotificationTap,
        ),
        Expanded(
          child: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, dashState) {
              return dashState.when(
                initial: () => const Center(
                  child: CircularProgressIndicator(color: GenboColors.coral),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: GenboColors.coral),
                ),
                loaded: (summary) => RefreshIndicator(
                  onRefresh: () => context.read<DashboardCubit>().load(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome', style: titleStyle),
                        const SizedBox(height: 8),
                        Container(
                          width: 40,
                          height: 3,
                          decoration: const BoxDecoration(
                            color: GenboColors.coral,
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          summary.headline,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You are signed in to Genbo mobile.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (summary.apiStatusMessage != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Service status: ${summary.apiStatusMessage}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: GenboColors.hint),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                error: (message) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: SelectableText.rich(
                    TextSpan(
                      text: message,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
