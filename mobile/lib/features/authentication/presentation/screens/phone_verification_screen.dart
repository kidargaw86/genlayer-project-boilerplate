import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_auth_shell.dart';
import 'package:mobile/core/widgets/genbo_info_banner.dart';
import 'package:mobile/core/widgets/genbo_inline_error.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';
import 'package:mobile/core/widgets/genbo_underlined_field.dart';
import 'package:mobile/features/authentication/presentation/auth_scope.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_state.dart';
import 'package:mobile/features/authentication/presentation/models/auth_enums.dart';
import 'package:mobile/features/dashboard/presentation/screens/mobile_dashboard_screen.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    super.key,
    required this.phone,
    this.alreadyRegisteredPendingConfirmation = false,
  });

  final String phone;
  final bool alreadyRegisteredPendingConfirmation;

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _otpController = TextEditingController();
  int _seconds = 180;
  Timer? _timer;
  String? _errorMessage;
  bool _loading = false;

  String? _validateOtp(String? value) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return 'Verification code is required';
    if (t.length < 6) return 'Enter all 6 digits';
    return null;
  }

  @override
  void initState() {
    super.initState();
    _otpController.addListener(() {
      if (mounted) setState(() {});
    });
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
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _confirm(
    BuildContext blocContext,
    BuildContext formContext,
  ) async {
    final form = Form.maybeOf(formContext);
    if (form == null || !form.validate()) return;
    setState(() {
      _errorMessage = null;
    });
    await blocContext.read<AuthCubit>().verifyPhone(
          phone: widget.phone,
          otp: _otpController.text.trim(),
        );
  }

  Future<void> _resend(BuildContext blocContext) async {
    if (_seconds > 0 || _loading) return;
    await blocContext.read<AuthCubit>().resendConfirmation(
          confirmationMethod: ConfirmationMethod.phone,
          phone: widget.phone,
        );
    if (!mounted) return;
    setState(() {
      _seconds = 180;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          state.whenOrNull(
            verificationSuccess: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MobileDashboardScreen(),
                ),
                (_) => false,
              );
            },
            error: (message) => setState(() => _errorMessage = message),
          );
        },
        builder: (context, state) {
          _loading = state.maybeWhen(loading: () => true, orElse: () => false);
          final otpOk = _otpController.text.trim().length == 6;
          return Scaffold(
            body: SafeArea(
              child: GenboAuthShell(
                title: 'Verify phone',
                leading: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    color: GenboColors.label,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                child: Form(
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Builder(
                    builder: (formContext) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.alreadyRegisteredPendingConfirmation)
                            const GenboInfoBanner(
                              message:
                                  'This account is already registered but not '
                                  'confirmed yet. Please complete phone '
                                  'verification.',
                            ),
                          Text(
                            'Enter the six-digit code sent to ${widget.phone}.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          GenboUnderlinedField(
                            label: '6-digit code',
                            controller: _otpController,
                            prefixIcon: Icons.pin_outlined,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            accentUnderline: true,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: _validateOtp,
                          ),
                          if (_errorMessage != null)
                            GenboInlineError(message: _errorMessage!),
                          const SizedBox(height: 8),
                          Text(
                            'Code expires in $_seconds seconds',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: GenboColors.hint),
                          ),
                          const SizedBox(height: 12),
                          GenboPrimaryButton(
                            label: 'Confirm',
                            loadingLabel: 'Confirming...',
                            isLoading: _loading,
                            onPressed: (otpOk && !_loading)
                                ? () => _confirm(context, formContext)
                                : null,
                          ),
                          TextButton(
                            onPressed: (_seconds <= 0 && !_loading)
                                ? () => _resend(context)
                                : null,
                            child: Text(
                              _seconds > 0
                                  ? 'Resend code in ${_seconds}s'
                                  : 'Resend code',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
