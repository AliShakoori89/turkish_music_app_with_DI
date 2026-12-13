import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Authentication_Page/Domain/entities/user.dart';
import 'package:ritim/Features/Authentication_Page/Domain/repositories/user_repository.dart';
import 'package:ritim/Features/Authentication_Page/Domain/useCases/check_user_exist.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_event.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_state.dart';

class FakeUserRepository implements UserRepository {
  bool shouldFail = false;

  Map<String, dynamic> userExistResult = {
    'message': 'User exists',
    'statusCode': 200,
  };

  String? receivedEmail;
  int userExistCallCount = 0;

  @override
  Future<Map<String, dynamic>> userExist(String email) async {
    if (shouldFail) {
      throw Exception('userExist failed');
    }

    userExistCallCount++;
    receivedEmail = email;
    return userExistResult;
  }

  @override
  Future<String?> requestPublic(String email) async =>
      throw UnimplementedError();

  @override
  Future<String?> firstStepLogin(String email) async =>
      throw UnimplementedError();

  @override
  Future<String?> secondLogin(
    String email,
    String verificationToken,
  ) async =>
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
  late LoginUserExistBloc bloc;

  LoginUserExistBloc createBloc() {
    return LoginUserExistBloc(CheckUserExist(repository));
  }

  Future<LoginUserExistState> dispatch(
    LoginUserExistEvent event,
  ) async {
    final stateFuture = bloc.stream.firstWhere(
      (state) => state.status != LoginUserExistStatus.loading,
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

  group('LoginUserExistBloc initial state', () {
    test('should have correct initial state', () {
      expect(bloc.state.status, LoginUserExistStatus.initial);
      expect(bloc.state.userExistMessage, isEmpty);
      expect(bloc.state.userExistStatus, isFalse);
    });
  });

  group('CheckUserExistEvent', () {
    test('should emit success when user exists', () async {
      final state = await dispatch(
        CheckUserExistEvent(email: 'test@example.com'),
      );

      expect(repository.userExistCallCount, 1);
      expect(repository.receivedEmail, 'test@example.com');

      expect(state.status, LoginUserExistStatus.success);
      expect(state.userExistMessage, 'User exists');
      expect(state.userExistStatus, isTrue);
    });

    test('should emit success when status code is not 200', () async {
      repository.userExistResult = {
        'message': 'User does not exist',
        'statusCode': 404,
      };

      final state = await dispatch(
        CheckUserExistEvent(email: 'new@example.com'),
      );

      expect(state.status, LoginUserExistStatus.success);
      expect(state.userExistMessage, 'User does not exist');
      expect(state.userExistStatus, isFalse);
    });

    test('should use empty message when response message is null', () async {
      repository.userExistResult = {
        'message': null,
        'statusCode': 200,
      };

      final state = await dispatch(
        CheckUserExistEvent(email: 'test@example.com'),
      );

      expect(state.status, LoginUserExistStatus.success);
      expect(state.userExistMessage, isEmpty);
      expect(state.userExistStatus, isTrue);
    });

    test('should emit error when checking user existence fails', () async {
      repository.shouldFail = true;

      final state = await dispatch(
        CheckUserExistEvent(email: 'test@example.com'),
      );

      expect(state.status, LoginUserExistStatus.error);
      expect(repository.userExistCallCount, 0);
    });
  });
}
