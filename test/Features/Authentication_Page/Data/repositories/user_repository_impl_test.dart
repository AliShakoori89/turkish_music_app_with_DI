import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Features/Authentication_Page/Data/dataSources/user_remote_data_source.dart';
import 'package:ritim/Features/Authentication_Page/Data/models/register_model.dart';
import 'package:ritim/Features/Authentication_Page/Data/models/user_model.dart';
import 'package:ritim/Features/Authentication_Page/Data/repositories/user_repository_impl.dart';
import 'package:ritim/Features/Authentication_Page/Domain/entities/user.dart';

class FakeUserRemoteDataSource extends UserRemoteDataSource {
  FakeUserRemoteDataSource() : super(dio: Dio(), apiKey: 'test');

  String? requestedEmail;
  String? requestedVerificationToken;
  String? receivedAccessToken;

  String? publicResult = 'public-success';
  String? firstStepResult = 'first-step-success';

  Map<String, dynamic> userExistResult = {
    'message': 'user exists',
    'success': true,
  };

  RegisterModel secondLoginResult = RegisterModel(
    success: true,
    data: 'test-access-token',
  );

  UserModel currentUserResult = UserModel(
    data: Data(
      id: 10,
      email: 'test@example.com',
      isAdmin: false,
      creationDate: '2026-01-01',
    ),
    success: true,
  );

  @override
  Future<String?> requestPublic(String email) async {
    requestedEmail = email;
    return publicResult;
  }

  @override
  Future<String?> firstStepLogin(String email) async {
    requestedEmail = email;
    return firstStepResult;
  }

  @override
  Future<Map<String, dynamic>> userExist(String email) async {
    requestedEmail = email;
    return userExistResult;
  }

  @override
  Future<RegisterModel> secondLogin(
    String email,
    String verificationToken,
  ) async {
    requestedEmail = email;
    requestedVerificationToken = verificationToken;
    return secondLoginResult;
  }

  @override
  Future<UserModel> getCurrentUser(String accessToken) async {
    receivedAccessToken = accessToken;
    return currentUserResult;
  }
}

void main() {
  late FakeUserRemoteDataSource remoteDataSource;
  late UserRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});

    remoteDataSource = FakeUserRemoteDataSource();

    repository = UserRepositoryImpl(
      remoteDataSource: remoteDataSource,
      preferencesProvider: SharedPreferences.getInstance,
    );
  });

  group('UserRepositoryImpl - Remote methods', () {
    test('requestPublic delegates to remote data source', () async {
      final result = await repository.requestPublic('test@example.com');

      expect(result, 'public-success');
      expect(remoteDataSource.requestedEmail, 'test@example.com');
    });

    test('firstStepLogin delegates to remote data source', () async {
      final result = await repository.firstStepLogin('test@example.com');

      expect(result, 'first-step-success');
      expect(remoteDataSource.requestedEmail, 'test@example.com');
    });

    test('userExist delegates to remote data source', () async {
      final result = await repository.userExist('test@example.com');

      expect(result['success'], true);
      expect(remoteDataSource.requestedEmail, 'test@example.com');
    });
  });

  group('UserRepositoryImpl - secondLogin', () {
    test('saves access token after successful login', () async {
      final result = await repository.secondLogin(
        'test@example.com',
        'verification-token',
      );

      expect(result, 'success');
      expect(
        remoteDataSource.requestedVerificationToken,
        'verification-token',
      );
      expect(await repository.getAccessTokenValue(), 'test-access-token');
    });

    test('does not save token when login fails', () async {
      remoteDataSource.secondLoginResult = RegisterModel(
        success: false,
        message: 'Login failed',
      );

      final result = await repository.secondLogin(
        'test@example.com',
        'invalid-token',
      );

      expect(result, 'Login failed');
      expect(await repository.getAccessTokenValue(), isNull);
    });

    test('does not save token when response data is invalid', () async {
      remoteDataSource.secondLoginResult = RegisterModel(
        success: true,
        data: 123,
      );

      final result = await repository.secondLogin(
        'test@example.com',
        'verification-token',
      );

      expect(result, 'ورود ناموفق بود');
      expect(await repository.getAccessTokenValue(), isNull);
    });
  });

  group('UserRepositoryImpl - Current user', () {
    test('gets current user using stored access token', () async {
      await repository.savedAccessTokenValue('stored-token');

      final user = await repository.getCurrentUser();

      expect(remoteDataSource.receivedAccessToken, 'stored-token');
      expect(user.id, 10);
      expect(user.email, 'test@example.com');
      expect(user.isAdmin, false);
    });

    test('throws StateError when access token is missing', () async {
      expect(
        () => repository.getCurrentUser(),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('UserRepositoryImpl - Local storage', () {
    test('saves and retrieves user data', () async {
      const user = User(
        id: 20,
        email: 'local@example.com',
        isAdmin: true,
        creationDate: '2026-02-01',
      );

      final saved = await repository.saveUserInLocalStorage(user);
      final retrieved = await repository.getUserInLocalStorage();

      expect(saved, true);
      expect(retrieved.id, user.id);
      expect(retrieved.email, user.email);
      expect(retrieved.isAdmin, user.isAdmin);
      expect(retrieved.creationDate, user.creationDate);
    });

    test('throws StateError when user data is missing', () async {
      expect(
        () => repository.getUserInLocalStorage(),
        throwsA(isA<StateError>()),
      );
    });

    test('removes access token and user data on logout', () async {
      const user = User(
        id: 20,
        email: 'local@example.com',
        isAdmin: true,
        creationDate: '2026-02-01',
      );

      await repository.savedAccessTokenValue('token-to-remove');
      await repository.saveUserInLocalStorage(user);

      expect(await repository.getAccessTokenValue(), 'token-to-remove');
      expect(
        (await repository.getUserInLocalStorage()).email,
        'local@example.com',
      );

      final removed = await repository.removeAccessTokenValue();

      expect(removed, true);
      expect(await repository.getAccessTokenValue(), isNull);

      expect(
            () => repository.getUserInLocalStorage(),
        throwsA(isA<StateError>()),
      );
    });
  });
}
