import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';

class RegisterResult {
  const RegisterResult({
    required this.success,
    this.message,
    this.pendingMethod,
    this.pendingEmail,
    this.pendingPhone,
    this.alreadyRegisteredPending = false,
  });

  final bool success;
  final String? message;
  final ConfirmationMethod? pendingMethod;
  final String? pendingEmail;
  final String? pendingPhone;
  final bool alreadyRegisteredPending;
}

abstract class AuthRepository {
  Future<(User user, String token)> login(String email, String password);

  /// Loads the current user using the stored access token.
  Future<User> fetchCurrentUser();

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  });

  Future<RegisterResult> register({
    required String name,
    required String email,
    required String confirmEmail,
    required String phone,
    required String role,
    required String? clientType,
    required ConfirmationMethod confirmationMethod,
    required bool acceptedTerms,
    required String password,
    required String passwordConfirmation,
  });

  Future<bool> verifyPhone(String phone, String otp);

  Future<void> resendConfirmation({
    required ConfirmationMethod confirmationMethod,
    String? email,
    String? phone,
  });

  Future<void> logout();
}
