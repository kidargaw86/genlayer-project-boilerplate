import 'package:flutter/material.dart';

class GenboPrimaryButton extends StatelessWidget {
  const GenboPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loadingLabel,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? loadingLabel;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final busy = isLoading;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: Text(busy ? (loadingLabel ?? label) : label),
      ),
    );
  }
}
