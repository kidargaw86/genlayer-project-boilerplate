import 'package:flutter/material.dart';

/// Toolbar row for [GenboCurvedScreenHeader]: optional back, centered title,
/// optional trailing (e.g. settings). Uses a fixed 48px side slot so the title
/// stays visually centered.
class GenboCurvedScreenHeadingRow extends StatelessWidget {
  const GenboCurvedScreenHeadingRow({
    super.key,
    required this.title,
    this.onBackPressed,
    this.backTooltip = 'Back',
    this.trailing,
  });

  final String title;
  final VoidCallback? onBackPressed;
  final String backTooltip;
  final Widget? trailing;

  static const double sideSlotWidth = 48;

  /// Shared style for the centered heading on coral (and similar) headers.
  static const TextStyle titleStyle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 18,
  );

  @override
  Widget build(BuildContext context) {
    final Widget leading = onBackPressed != null
        ? SizedBox(
            width: sideSlotWidth,
            height: sideSlotWidth,
            child: IconButton(
              tooltip: backTooltip,
              onPressed: onBackPressed,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          )
        : const SizedBox(width: sideSlotWidth, height: sideSlotWidth);

    final Widget endSlot = trailing != null
        ? SizedBox(
            width: sideSlotWidth,
            height: sideSlotWidth,
            child: Center(
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: trailing!,
              ),
            ),
          )
        : const SizedBox(width: sideSlotWidth, height: sideSlotWidth);

    return Row(
      children: [
        leading,
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
        ),
        endSlot,
      ],
    );
  }
}
