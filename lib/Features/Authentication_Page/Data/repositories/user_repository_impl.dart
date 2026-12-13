import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../Domain/entities/user.dart';
import '../../Domain/repositories/user_repository.dart';
import '../dataSources/user_remote_data_source.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  static const String _accessTokenKey = 'accessToken';
  static const String _userDataKey = 'userData';

  final UserRemoteDataSource _remoteDataSource;
  final Future<SharedPreferences> Function() _getPreferences;

  UserRepositoryImpl({
    UserRemoteDataSource? remoteDataSource,
    Future<SharedPreferences> Function()? preferencesProvider,
  })  : _remoteDataSource = remoteDataSource ?? UserRemoteDataSource(),
        _getPreferences = preferencesProvider ?? SharedPreferences.getInstance;

  @override
  Future<String?> requestPublic(String email) {
    return _remoteDataSource.requestPublic(email);
  }

  @override
  Future<String?> firstStepLogin(String email) {
    return _remoteDataSource.firstStepLogin(email);
  }

  @override
  Future<Map<String, dynamic>> userExist(String email) {
    return _remoteDataSource.userExist(email);
  }

  @override
  Future<String?> secondLogin(
    String email,
    String verificationToken,
  ) async {
    final result = await _remoteDataSource.secondLogin(
      email,
      verificationToken,
    );

    if (result.success != true) {
      return result.message ?? 'ورود ناموفق بود';
    }

    final accessToken = result.data;

    if (accessToken is! String || accessToken.isEmpty) {
      return result.message ?? 'ورود ناموفق بود';
    }

    await savedAccessTokenValue(accessToken);

    return 'success';
  }

  @override
  Future<User> getCurrentUser() async {
    final accessToken = await getAccessTokenValue();

    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('Access token not found');
    }

    final userModel = await _remoteDataSource.getCurrentUser(
      accessToken,
    );

    return userModel.toEntity();
  }

  @override
  Future<bool> saveUserInLocalStorage(User user) async {
    final preferences = await _getPreferences();

    final userModel = UserModel.fromEntity(user);

    return preferences.setString(
      _userDataKey,
      jsonEncode(userModel.toJson()),
    );
  }

  @override
  Future<User> getUserInLocalStorage() async {
    final preferences = await _getPreferences();

    final userData = preferences.getString(_userDataKey);

    if (userData == null || userData.isEmpty) {
      throw StateError('User data not found');
    }

    final decodedData = jsonDecode(userData);

    if (decodedData is! Map<String, dynamic>) {
      throw const FormatException('Invalid user data format');
    }

    return UserModel.fromJson(decodedData).toEntity();
  }

  @override
  Future<void> savedAccessTokenValue(String accessToken) async {
    final preferences = await _getPreferences();

    await preferences.setString(_accessTokenKey, accessToken);
  }

  @override
  Future<String?> getAccessTokenValue() async {
    final preferences = await _getPreferences();

    return preferences.getString(_accessTokenKey);
  }

  @override
  Future<bool> removeAccessTokenValue() async {
    final preferences = await _getPreferences();

    final accessTokenRemoved = await preferences.remove(_accessTokenKey);
    final userDataRemoved = await preferences.remove(_userDataKey);

    return accessTokenRemoved && userDataRemoved;
  }
}
