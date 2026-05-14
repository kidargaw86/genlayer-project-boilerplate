import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/session_store.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_curved_screen_header.dart';
import 'package:mobile/core/widgets/genbo_curved_screen_heading_row.dart';
import 'package:mobile/core/widgets/genbo_inline_error.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';
import 'package:mobile/core/widgets/genbo_success_confirmation_screen.dart';
import 'package:mobile/core/widgets/genbo_underlined_field.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/screens/login_screen.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _currentFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _currentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _showCurrentErrors = false;
  bool _showPasswordErrors = false;
  bool _showConfirmErrors = false;
  String? _errorMessage;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _currentFocus.addListener(_onCurrentFocusChange);
    _passwordFocus.addListener(_onPasswordFocusChange);
    _confirmFocus.addListener(_onConfirmFocusChange);
  }

  void _onCurrentFocusChange() {
    if (!_currentFocus.hasFocus) {
      setState(() => _showCurrentErrors = true);
      _formKey.currentState?.validate();
    }
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocus.hasFocus) {
      setState(() => _showPasswordErrors = true);
      _formKey.currentState?.validate();
    }
  }

  void _onConfirmFocusChange() {
    if (!_confirmFocus.hasFocus) {
      setState(() => _showConfirmErrors = true);
      _formKey.currentState?.validate();
    }
  }

  @override
  void dispose() {
    _currentFocus.removeListener(_onCurrentFocusChange);
    _passwordFocus.removeListener(_onPasswordFocusChange);
    _confirmFocus.removeListener(_onConfirmFocusChange);
    _currentFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _currentController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _showCurrentErrors = true;
      _showPasswordErrors = true;
      _showConfirmErrors = true;
      _errorMessage = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _submitting = true);
    try {
      final message = await context.read<AuthCubit>().changePassword(
        currentPassword: _currentController.text,
        password: _passwordController.text,
        passwordConfirmation: _confirmController.text,
      );
      if (!mounted) {
        return;
      }

      if (message != null) {
        setState(() => _errorMessage = message);
        _scrollToBottomAfterFrame();
        return;
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) {
          return;
        }
        final auth = context.read<AuthCubit>();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (ctx) => GenboSuccessConfirmationScreen(
              title: 'Password updated!',
              message:
                  'Your password was changed successfully. For your '
                  'security, you will be signed out. Tap Confirm, then sign '
                  'in again with your new password.',
              actionLabel: 'Confirm',
              onAction: () => _signOutAfterPasswordChange(auth, ctx),
            ),
          ),
        );
      });
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = _userFacingError(e));
        _scrollToBottomAfterFrame();
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _signOutAfterPasswordChange(
    AuthCubit auth,
    BuildContext confirmationContext,
  ) async {
    try {
      await auth.logout();
    } catch (_) {
      // Ignore API failures; local session is still cleared below.
    } finally {
      await SessionStore().clearAllTokens();
    }
    if (!confirmationContext.mounted) {
      return;
    }
    Navigator.of(confirmationContext, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  static String _userFacingError(Object e) {
    final raw = e.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length).trim();
    }
    return raw;
  }

  void _scrollToBottomAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GenboCurvedScreenHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GenboCurvedScreenHeadingRow(
                  title: 'Change password',
                  onBackPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Use at least 8 characters. Your new password '
                        'must differ from the current one.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: GenboColors.label,
                        ),
                      ),
                      const SizedBox(height: 20),
                      GenboUnderlinedPasswordField(
                        label: 'Current password',
                        controller: _currentController,
                        focusNode: _currentFocus,
                        hintText: 'Enter current password',
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                        validator: (value) {
                          if (!_showCurrentErrors) return null;
                          if (value == null || value.isEmpty) {
                            return 'Current password is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      GenboUnderlinedPasswordField(
                        label: 'New password',
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        hintText: 'At least 8 characters',
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                        validator: (value) {
                          if (!_showPasswordErrors) return null;
                          if (value == null || value.isEmpty) {
                            return 'New password is required';
                          }
                          if (value.length < 8) {
                            return 'Use at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      GenboUnderlinedPasswordField(
                        label: 'Confirm new password',
                        controller: _confirmController,
                        focusNode: _confirmFocus,
                        hintText: 'Re-enter new password',
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) {
                          if (!_showConfirmErrors) return null;
                          if (value == null || value.isEmpty) {
                            return 'Confirm your new password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        GenboInlineError(message: _errorMessage!),
                      ],
                      const SizedBox(height: 24),
                      GenboPrimaryButton(
                        label: 'Update password',
                        isLoading: _submitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
