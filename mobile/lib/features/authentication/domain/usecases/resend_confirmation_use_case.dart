import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

class ResendConfirmationUseCase {
  const ResendConfirmationUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required ConfirmationMethod confirmationMethod,
    String? email,
    String? phone,
  }) {
    return _repository.resendConfirmation(
      confirmationMethod: confirmationMethod,
      email: email,
      phone: phone,
    );
  }
}
