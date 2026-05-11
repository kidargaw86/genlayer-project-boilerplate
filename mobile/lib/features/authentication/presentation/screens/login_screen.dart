import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_auth_footer.dart';
import 'package:mobile/core/widgets/genbo_auth_shell.dart';
import 'package:mobile/core/widgets/genbo_inline_error.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';
import 'package:mobile/core/widgets/genbo_underlined_field.dart';
import 'package:mobile/features/authentication/presentation/auth_scope.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_state.dart';
import 'package:mobile/features/authentication/presentation/screens/register_screen.dart';
import 'package:mobile/features/dashboard/presentation/screens/mobile_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Inline errors for email only after it loses focus (or on submit).
  bool _showEmailErrors = false;

  /// Inline errors for password only after it loses focus (or on submit).
  bool _showPasswordErrors = false;

  String? _errorMessage;
  bool _rememberMe = true;

  void _onEmailFocusChange() {
    if (!_emailFocus.hasFocus) {
      setState(() => _showEmailErrors = true);
      _formKey.currentState?.validate();
    }
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocus.hasFocus) {
      setState(() => _showPasswordErrors = true);
      _formKey.currentState?.validate();
    }
  }

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onEmailFocusChange);
    _passwordFocus.addListener(_onPasswordFocusChange);
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_onEmailFocusChange);
    _passwordFocus.removeListener(_onPasswordFocusChange);
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext blocContext) async {
    setState(() {
      _showEmailErrors = true;
      _showPasswordErrors = true;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    await blocContext.read<AuthCubit>().signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );
  }

  void _forgotPassword(BuildContext dialogContext) {
    showDialog<void>(
      context: dialogContext,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Forgot password'),
            content: const Text(
              'Password recovery is not available in the app yet. '
              'Please contact support if you need help.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          state.whenOrNull(
            authenticated: (user, token) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => const MobileDashboardScreen(),
                ),
              );
            },
            error: (message) => setState(() => _errorMessage = message),
          );
        },
        builder: (context, state) {
          final loading = state.maybeWhen(
            loading: () => true,
            orElse: () => false,
          );
          return Scaffold(
            body: SafeArea(
              child: GenboAuthShell(
                title: 'Sign in',
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GenboUnderlinedField(
                        label: 'Email',
                        controller: _emailController,
                        focusNode: _emailFocus,
                        prefixIcon: Icons.mail_outline_rounded,
                        hintText: 'demo@email.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                        accentUnderline: true,
                        validator: (value) {
                          if (!_showEmailErrors) return null;
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return 'Email is required';
                          if (!v.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      GenboUnderlinedPasswordField(
                        label: 'Password',
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        hintText: 'enter your password',
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (!_showPasswordErrors) return null;
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 8) {
                            return 'Use at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged:
                                (v) => setState(
                                  () => _rememberMe = v ?? false,
                                ),
                          ),
                          const Expanded(
                            child: Text(
                              'Remember me',
                              style: TextStyle(color: GenboColors.label),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _forgotPassword(context),
                            child: const Text('Forgot password?'),
                          ),
                        ],
                      ),
                      if (_errorMessage != null)
                        GenboInlineError(message: _errorMessage!),
                      const SizedBox(height: 12),
                      GenboPrimaryButton(
                        label: 'Login',
                        loadingLabel: 'Signing in...',
                        isLoading: loading,
                        onPressed: () => _submit(context),
                      ),
                      GenboAuthFooter(
                        prompt: "Don't have an Account? ",
                        actionLabel: 'Sign up',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                      ),
                    ],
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
