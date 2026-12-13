
// logout_user.dart
import '../repositories/user_repository.dart';

class LogoutUser {
  const LogoutUser(this._repository);

  final UserRepository _repository;

  Future<bool> call() {
    return _repository.removeAccessTokenValue();
  }
}
