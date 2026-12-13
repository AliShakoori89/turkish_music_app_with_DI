
// second_step_login.dart
import '../repositories/user_repository.dart';

class SecondStepLogin {
  const SecondStepLogin(this._repository);

  final UserRepository _repository;

  Future<String?> call(String email, String verificationToken) {
    return _repository.secondLogin(email, verificationToken);
  }
}
