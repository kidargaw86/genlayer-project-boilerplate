import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_auth_shell.dart';
import 'package:mobile/core/widgets/genbo_info_banner.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';
import 'package:mobile/features/authentication/presentation/auth_scope.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/models/auth_enums.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    super.key,
    required this.email,
    this.alreadyRegisteredPendingConfirmation = false,
  });

  final String email;
  final bool alreadyRegisteredPendingConfirmation;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  int _seconds = 900;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds <= 0) {
        timer.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _resend(BuildContext blocContext) async {
    await blocContext.read<AuthCubit>().resendConfirmation(
      confirmationMethod: ConfirmationMethod.email,
      email: widget.email,
    );
    if (!mounted) return;
    setState(() => _seconds = 900);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      child: Scaffold(
        body: SafeArea(
          child: GenboAuthShell(
            title: 'Verify email',
            leading: Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: GenboColors.label,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.alreadyRegisteredPendingConfirmation)
                  const GenboInfoBanner(
                    message:
                        'This account is already registered but not confirmed '
                        'yet. Please complete email verification.',
                  ),
                Text(
                  'A confirmation email was sent to ${widget.email}.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Open your inbox and tap the verification link. '
                  'When you are done, continue to sign in.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: GenboColors.hint,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Link refresh window: $_seconds s',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: GenboColors.hint),
                ),
                const SizedBox(height: 16),
                GenboPrimaryButton(
                  label: 'I have verified, continue',
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
                TextButton(
                  onPressed: () => _resend(context),
                  child: const Text('Resend email'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
