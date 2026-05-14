import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';

/// Full-screen confirmation / success layout: illustration, title, message,
/// primary action. Theming uses [ThemeData] + [GenboColors]; only the vertical
/// structure mirrors common success screens (hero, heading, copy, CTA).
///
/// [onAction] should typically [Navigator.pop], sign out, or replace the stack.
class GenboSuccessConfirmationScreen extends StatelessWidget {
  const GenboSuccessConfirmationScreen({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.illustration,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  /// Optional hero; defaults to a simple themed success mark.
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topPad = MediaQuery.sizeOf(context).height * 0.04;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(top: topPad, bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: illustration ??
                            const _DefaultSuccessIllustration(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: GenboColors.hint,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GenboPrimaryButton(
                label: actionLabel,
                onPressed: onAction,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _DefaultSuccessIllustration extends StatelessWidget {
  const _DefaultSuccessIllustration();

  @override
  Widget build(BuildContext context) {
    final maxContentWidth = MediaQuery.sizeOf(context).width - 48;
    final side = (maxContentWidth * 0.52).clamp(160.0, 228.0);

    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: GenboColors.surfaceWash,
        border: Border.all(
          color: GenboColors.coral.withValues(alpha: 0.28),
          width: 2,
        ),
      ),
      child: Icon(
        Icons.check_rounded,
        size: side * 0.42,
        color: GenboColors.coral,
      ),
    );
  }
}
