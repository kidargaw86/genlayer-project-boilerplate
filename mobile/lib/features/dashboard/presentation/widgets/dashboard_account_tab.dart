import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';

class DashboardAccountTab extends StatelessWidget {
  const DashboardAccountTab({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: GenboColors.label,
        );

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Account', style: titleStyle),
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
          'Profile and settings will live here.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: GenboColors.label,
              ),
        ),
        const SizedBox(height: 32),
        GenboPrimaryButton(
          label: 'Sign out',
          onPressed: onSignOut,
        ),
      ],
    );
  }
}
