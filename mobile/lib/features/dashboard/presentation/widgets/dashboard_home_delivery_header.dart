import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

/// Light template bar: location (left), search + bell (right). Matches app theme.
class DashboardHomeDeliveryHeader extends StatelessWidget {
  const DashboardHomeDeliveryHeader({
    super.key,
    required this.locationName,
    required this.unreadNotificationCount,
    required this.onLocationTap,
    required this.onSearchTap,
    required this.onNotificationTap,
  });

  /// `null` or empty → shows “no location” copy (tap still opens picker).
  final String? locationName;
  final int unreadNotificationCount;
  final VoidCallback onLocationTap;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    const barColor = GenboColors.surfaceWash;
    final subtitleStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: GenboColors.hint,
          fontSize: 12,
        );
    final baseTitle =
        Theme.of(context).textTheme.titleMedium ?? const TextStyle(fontSize: 18);
    final titleStyle = baseTitle.copyWith(
      color: GenboColors.label,
      fontWeight: FontWeight.w700,
      fontSize: 18,
    );
    final noLocationTitleStyle = baseTitle.copyWith(
      color: GenboColors.label,
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );
    final noLocationHintStyle = baseTitle.copyWith(
      color: GenboColors.hint,
      fontWeight: FontWeight.w500,
      fontSize: 13,
    );

    final hasLocation =
        locationName != null && locationName!.trim().isNotEmpty;
    final bottomLine = hasLocation ? locationName!.trim() : '';

    return Material(
      color: barColor,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: GenboColors.dividerMuted),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, top + 8, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.location_on,
                color: GenboColors.coral,
                size: 28,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: onLocationTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Delivering to', style: subtitleStyle),
                        const SizedBox(height: 2),
                        if (hasLocation)
                          Text(
                            bottomLine,
                            style: titleStyle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        else ...[
                          Text(
                            'No location set',
                            style: noLocationTitleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap to choose or add a saved address',
                            style: noLocationHintStyle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onSearchTap,
                icon: const Icon(Icons.search, color: GenboColors.label),
                tooltip: 'Search',
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: onNotificationTap,
                    icon: Icon(
                      unreadNotificationCount > 0
                          ? Icons.notifications
                          : Icons.notifications_outlined,
                      color: GenboColors.label,
                    ),
                    tooltip: 'Notifications',
                  ),
                  if (unreadNotificationCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: _UnreadBadge(count: unreadNotificationCount),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
