import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<(User user, String token)> call(String email, String password) {
    return _repository.login(email, password);
  }
}
