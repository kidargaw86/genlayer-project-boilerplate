import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

class GenboInfoBanner extends StatelessWidget {
  const GenboInfoBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GenboColors.coral.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: GenboColors.warningBanner.withValues(alpha: 0.35),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SelectableText.rich(
            TextSpan(
              text: message,
              style: const TextStyle(
                color: GenboColors.warningBanner,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
