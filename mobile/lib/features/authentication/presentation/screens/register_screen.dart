import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_auth_footer.dart';
import 'package:mobile/core/widgets/genbo_auth_shell.dart';
import 'package:mobile/core/widgets/genbo_inline_error.dart';
import 'package:mobile/core/widgets/genbo_primary_button.dart';
import 'package:mobile/core/widgets/genbo_section_label.dart';
import 'package:mobile/core/widgets/genbo_underlined_field.dart';
import 'package:mobile/features/authentication/presentation/auth_scope.dart';
import 'package:mobile/features/authentication/presentation/models/auth_enums.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_state.dart';
import 'package:mobile/features/authentication/presentation/screens/email_verification_screen.dart';
import 'package:mobile/features/authentication/presentation/screens/phone_verification_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _termsFieldKey = GlobalKey<FormFieldState<bool>>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _confirmEmailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole _role = UserRole.client;
  ClientType _clientType = ClientType.shop;
  ConfirmationMethod _confirmationMethod = ConfirmationMethod.phone;
  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _confirmEmailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateEthiopianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final regex = RegExp(r'^(\+2519\d{8}|09\d{8})$');
    if (!regex.hasMatch(value.trim())) {
      return 'Use Ethiopian format: +2519XXXXXXXX or 09XXXXXXXX';
    }
    return null;
  }

  Future<void> _submit(
    BuildContext blocContext,
    BuildContext formContext,
  ) async {
    final form = Form.maybeOf(formContext);
    if (form == null || !form.validate()) return;

    setState(() {
      _errorMessage = null;
    });

    final acceptedTerms = _termsFieldKey.currentState?.value == true;

    await blocContext.read<AuthCubit>().register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          confirmEmail: _confirmEmailController.text.trim(),
          phone: _phoneController.text.trim(),
          role: _role.name,
          clientType: _role == UserRole.client ? _clientType.name : null,
          confirmationMethod: _confirmationMethod,
          acceptedTerms: acceptedTerms,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          state.whenOrNull(
            registrationNextStep: (
              method,
              email,
              phone,
              alreadyRegisteredPending,
            ) {
              if (method == ConfirmationMethod.phone) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder:
                        (_) => PhoneVerificationScreen(
                          phone: phone ?? _phoneController.text.trim(),
                          alreadyRegisteredPendingConfirmation:
                              alreadyRegisteredPending,
                        ),
                  ),
                );
                return;
              }

              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (_) => EmailVerificationScreen(
                        email: email ?? _emailController.text.trim(),
                        alreadyRegisteredPendingConfirmation:
                            alreadyRegisteredPending,
                      ),
                ),
              );
            },
            error: (message) => setState(() => _errorMessage = message),
          );
        },
        builder: (context, state) {
          _loading = state.maybeWhen(loading: () => true, orElse: () => false);
          return Scaffold(
            body: SafeArea(
              child: GenboAuthShell(
                title: 'Create account',
                leading: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    color: GenboColors.label,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                child: Form(
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Builder(
                    builder:
                        (formContext) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GenboUnderlinedField(
                              label: 'Full name',
                              controller: _nameController,
                              prefixIcon: Icons.person_outline_rounded,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Full name is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            GenboUnderlinedField(
                              label: 'Email',
                              controller: _emailController,
                              prefixIcon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              accentUnderline: true,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                final t = v?.trim() ?? '';
                                if (t.isEmpty) return 'Email is required';
                                if (!t.contains('@')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            GenboUnderlinedField(
                              label: 'Confirm email',
                              controller: _confirmEmailController,
                              prefixIcon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                final t = v?.trim() ?? '';
                                if (t.isEmpty) {
                                  return 'Confirm your email address';
                                }
                                if (t != _emailController.text.trim()) {
                                  return 'Emails must match';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            GenboUnderlinedField(
                              label: 'Phone',
                              controller: _phoneController,
                              prefixIcon: Icons.phone_android_rounded,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: _validateEthiopianPhone,
                            ),
                            const SizedBox(height: 12),
                            GenboUnderlinedPasswordField(
                              label: 'Password',
                              controller: _passwordController,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Password is required';
                                }
                                if (v.length < 8) {
                                  return 'Use at least 8 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            GenboUnderlinedPasswordField(
                              label: 'Confirm password',
                              controller: _confirmPasswordController,
                              textInputAction: TextInputAction.next,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Confirm your password';
                                }
                                if (v != _passwordController.text) {
                                  return 'Passwords must match';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            const GenboSectionLabel('Are you a?'),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  UserRole.values.map((role) {
                                    return ChoiceChip(
                                      label: Text(
                                        role.name[0].toUpperCase() +
                                            role.name.substring(1),
                                      ),
                                      selected: _role == role,
                                      onSelected:
                                          (_) => setState(() => _role = role),
                                    );
                                  }).toList(),
                            ),
                            if (_role == UserRole.client) ...[
                              const GenboSectionLabel('Client type'),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children:
                                    ClientType.values.map((type) {
                                      return ChoiceChip(
                                        label: Text(
                                          type.name[0].toUpperCase() +
                                              type.name.substring(1),
                                        ),
                                        selected: _clientType == type,
                                        onSelected:
                                            (_) => setState(
                                              () => _clientType = type,
                                            ),
                                      );
                                    }).toList(),
                              ),
                            ],
                            const GenboSectionLabel('Confirm via'),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  ConfirmationMethod.values.map((method) {
                                    return ChoiceChip(
                                      label: Text(method.name),
                                      selected: _confirmationMethod == method,
                                      onSelected:
                                          (_) => setState(
                                            () => _confirmationMethod = method,
                                          ),
                                    );
                                  }).toList(),
                            ),
                            const SizedBox(height: 8),
                            FormField<bool>(
                              key: _termsFieldKey,
                              initialValue: false,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              validator: (v) {
                                if (v == true) return null;
                                return 'Please accept the terms to continue';
                              },
                              builder: (fieldState) {
                                return CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: fieldState.value ?? false,
                                  onChanged: (value) {
                                    fieldState.didChange(value ?? false);
                                  },
                                  title: const Text(
                                    'I agree to Terms and Conditions',
                                  ),
                                );
                              },
                            ),
                            const Text(
                              'Read terms: https://example.com/terms',
                              style: TextStyle(
                                fontSize: 12,
                                color: GenboColors.hint,
                              ),
                            ),
                            if (_errorMessage != null)
                              GenboInlineError(message: _errorMessage!),
                            const SizedBox(height: 12),
                            GenboPrimaryButton(
                              label: 'Register',
                              loadingLabel: 'Registering...',
                              isLoading: _loading,
                              onPressed: () => _submit(context, formContext),
                            ),
                            GenboAuthFooter(
                              prompt: 'Already have an account? ',
                              actionLabel: 'Sign in',
                              onAction: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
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
