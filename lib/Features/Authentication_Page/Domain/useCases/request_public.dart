
// request_public.dart
import '../repositories/user_repository.dart';

class RequestPublic {
  const RequestPublic(this._repository);

  final UserRepository _repository;

  Future<String?> call(String email) {
    return _repository.requestPublic(email);
  }
}
