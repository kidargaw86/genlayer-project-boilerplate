import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<RegisterResult> call({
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
  }) {
    return _repository.register(
      name: name,
      email: email,
      confirmEmail: confirmEmail,
      phone: phone,
      role: role,
      clientType: clientType,
      confirmationMethod: confirmationMethod,
      acceptedTerms: acceptedTerms,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
