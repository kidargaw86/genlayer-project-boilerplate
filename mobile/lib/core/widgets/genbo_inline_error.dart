import 'package:flutter/material.dart';

/// Inline error text for forms (prefer over SnackBars for validation UX).
class GenboInlineError extends StatelessWidget {
  const GenboInlineError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: SelectableText.rich(
        TextSpan(
          text: message,
          style: const TextStyle(color: Colors.red, fontSize: 14),
        ),
      ),
    );
  }
}
