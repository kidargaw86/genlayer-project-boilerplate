import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

class VerifyPhoneUseCase {
  const VerifyPhoneUseCase(this._repository);

  final AuthRepository _repository;

  Future<bool> call(String phone, String otp) {
    return _repository.verifyPhone(phone, otp);
  }
}
