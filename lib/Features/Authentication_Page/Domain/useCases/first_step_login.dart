
// first_step_login.dart
import '../repositories/user_repository.dart';

class FirstStepLogin {
  const FirstStepLogin(this._repository);

  final UserRepository _repository;

  Future<String?> call(String email) {
    return _repository.firstStepLogin(email);
  }
}
