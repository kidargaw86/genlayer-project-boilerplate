import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

class DashboardOrderTab extends StatelessWidget {
  const DashboardOrderTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Orders will appear here once you start placing them.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: GenboColors.label,
                height: 1.4,
              ),
        ),
      ),
    );
  }
}
