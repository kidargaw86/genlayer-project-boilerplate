import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

class GenboScreenTitle extends StatelessWidget {
  const GenboScreenTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme.headlineSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: theme?.copyWith(
                fontWeight: FontWeight.bold,
                color: GenboColors.label,
              ) ??
              const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: GenboColors.label,
              ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 48,
          height: 3,
          decoration: const BoxDecoration(
            color: GenboColors.coral,
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ],
    );
  }
}
