import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Authentication_Page/Domain/entities/user.dart';
import 'package:ritim/Features/Authentication_Page/Domain/repositories/user_repository.dart';
import 'package:ritim/Features/Authentication_Page/Domain/useCases/first_step_login.dart';
import 'package:ritim/Features/Authentication_Page/Domain/useCases/second_step_login.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_bloc/bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_bloc/event.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_bloc/state.dart';

class FakeUserRepository implements UserRepository {
  final Set<String> failures = {};

  String? firstLoginResult = 'success';
  String? secondLoginResult = 'success';

  String? receivedEmail;
  String? receivedVerificationToken;

  int firstStepLoginCallCount = 0;
  int secondLoginCallCount = 0;

  void _throwIfNeeded(String method) {
    if (failures.contains(method)) {
      throw Exception('$method failed');
    }
  }

  @override
  Future<String?> firstStepLogin(String email) async {
    _throwIfNeeded('firstStepLogin');
    firstStepLoginCallCount++;
    receivedEmail = email;
    return firstLoginResult;
  }

  @override
  Future<String?> secondLogin(
    String email,
    String verificationToken,
  ) async {
    _throwIfNeeded('secondLogin');
    secondLoginCallCount++;
    receivedEmail = email;
    receivedVerificationToken = verificationToken;
    return secondLoginResult;
  }

  @override
  Future<String?> requestPublic(String email) async =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> userExist(String email) async =>
      throw UnimplementedError();

  @override
  Future<User> getCurrentUser() async =>
      throw UnimplementedError();

  @override
  Future<bool> saveUserInLocalStorage(User user) async =>
      throw UnimplementedError();

  @override
  Future<User> getUserInLocalStorage() async =>
      throw UnimplementedError();

  @override
  Future<void> savedAccessTokenValue(String accessToken) async =>
      throw UnimplementedError();

  @override
  Future<String?> getAccessTokenValue() async =>
      throw UnimplementedError();

  @override
  Future<bool> removeAccessTokenValue() async =>
      throw UnimplementedError();
}

void main() {
  late FakeUserRepository repository;
  late LoginUserBloc bloc;

  LoginUserBloc createBloc() {
    return LoginUserBloc(
      firstStepLogin: FirstStepLogin(repository),
      secondStepLogin: SecondStepLogin(repository),
    );
  }

  Future<LoginUserState> dispatch(LoginUserEvent event) async {
    final stateFuture = bloc.stream.firstWhere(
      (state) => state.status != UserStatus.loading,
    );

    bloc.add(event);

    return stateFuture;
  }

  setUp(() {
    repository = FakeUserRepository();
    bloc = createBloc();
  });

  tearDown(() async {
    await bloc.close();
  });

  group('LoginUserBloc initial state', () {
    test('should have correct initial state', () {
      expect(bloc.state.status, UserStatus.initial);
      expect(bloc.state.userExist, isEmpty);
      expect(bloc.state.firstLoginStatus, isFalse);
      expect(bloc.state.firstLoginMessage, isEmpty);
      expect(bloc.state.secondRegisterStatus, isFalse);
    });
  });

  group('FirstLoginEvent', () {
    test('should complete first login successfully', () async {
      final state = await dispatch(
        FirstLoginEvent(email: 'test@example.com'),
      );

      expect(repository.firstStepLoginCallCount, 1);
      expect(repository.receivedEmail, 'test@example.com');

      expect(state.status, UserStatus.success);
      expect(state.firstLoginStatus, isTrue);
      expect(state.firstLoginMessage, 'success');
    });

    test('should emit success with false status when login result is not success',
        () async {
      repository.firstLoginResult = 'invalid_email';

      final state = await dispatch(
        FirstLoginEvent(email: 'invalid@example.com'),
      );

      expect(state.status, UserStatus.success);
      expect(state.firstLoginStatus, isFalse);
      expect(state.firstLoginMessage, 'invalid_email');
    });

    test('should emit error when first login throws', () async {
      repository.failures.add('firstStepLogin');

      final state = await dispatch(
        FirstLoginEvent(email: 'test@example.com'),
      );

      expect(state.status, UserStatus.error);
      expect(repository.firstStepLoginCallCount, 0);
    });
  });

  group('SecondLoginEvent', () {
    test('should complete second login successfully', () async {
      final state = await dispatch(
        SecondLoginEvent(
          email: 'test@example.com',
          verificationToken: 'verification-token',
        ),
      );

      expect(repository.secondLoginCallCount, 1);
      expect(repository.receivedEmail, 'test@example.com');
      expect(
        repository.receivedVerificationToken,
        'verification-token',
      );

      expect(state.status, UserStatus.success);
      expect(state.secondRegisterStatus, isTrue);
    });

    test('should emit success with false status when login result is not success',
        () async {
      repository.secondLoginResult = 'invalid_code';

      final state = await dispatch(
        SecondLoginEvent(
          email: 'test@example.com',
          verificationToken: 'wrong-token',
        ),
      );

      expect(state.status, UserStatus.success);
      expect(state.secondRegisterStatus, isFalse);
    });

    test('should emit error when second login throws', () async {
      repository.failures.add('secondLogin');

      final state = await dispatch(
        SecondLoginEvent(
          email: 'test@example.com',
          verificationToken: 'verification-token',
        ),
      );

      expect(state.status, UserStatus.error);
      expect(repository.secondLoginCallCount, 0);
    });
  });
}
