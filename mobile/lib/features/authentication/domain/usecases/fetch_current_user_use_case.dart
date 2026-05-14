import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

class FetchCurrentUserUseCase {
  const FetchCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  Future<User> call() => _repository.fetchCurrentUser();
}
