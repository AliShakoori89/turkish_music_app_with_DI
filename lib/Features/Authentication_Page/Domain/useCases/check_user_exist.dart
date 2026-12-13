
// check_user_exist.dart
import '../repositories/user_repository.dart';

class CheckUserExist {
  const CheckUserExist(this._repository);

  final UserRepository _repository;

  Future<Map<String, dynamic>> call(String email) {
    return _repository.userExist(email);
  }
}
