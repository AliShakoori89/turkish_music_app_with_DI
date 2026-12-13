import '../entities/user.dart';

abstract class UserRepository {
  Future<String?> requestPublic(String email);

  Future<String?> firstStepLogin(String email);

  Future<Map<String, dynamic>> userExist(String email);

  Future<String?> secondLogin(
      String email,
      String verificationToken,
      );

  Future<User> getCurrentUser();

  Future<bool> saveUserInLocalStorage(User user);

  Future<User> getUserInLocalStorage();

  Future<void> savedAccessTokenValue(String accessToken);

  Future<String?> getAccessTokenValue();

  Future<bool> removeAccessTokenValue();
}