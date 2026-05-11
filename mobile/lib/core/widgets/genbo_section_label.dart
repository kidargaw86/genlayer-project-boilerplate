import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

class GenboSectionLabel extends StatelessWidget {
  const GenboSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: GenboColors.label,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
