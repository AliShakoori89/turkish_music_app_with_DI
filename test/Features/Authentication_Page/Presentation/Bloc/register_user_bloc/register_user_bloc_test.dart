import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Authentication_Page/Domain/entities/user.dart';
import 'package:ritim/Features/Authentication_Page/Domain/repositories/user_repository.dart';
import 'package:ritim/Features/Authentication_Page/Domain/useCases/request_public.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/register_user_bloc/bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/register_user_bloc/event.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/register_user_bloc/state.dart';

class FakeUserRepository implements UserRepository {
  bool shouldFail = false;
  String? requestPublicResult = 'success';
  String? receivedEmail;
  int requestPublicCallCount = 0;

  @override
  Future<String?> requestPublic(String email) async {
    if (shouldFail) {
      throw Exception('requestPublic failed');
    }

    requestPublicCallCount++;
    receivedEmail = email;
    return requestPublicResult;
  }

  @override
  Future<String?> firstStepLogin(String email) async =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> userExist(String email) async =>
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
  late RegisterUserBloc bloc;

  Future<RegisterUserState> dispatch(
    RegistrationUserEvent event,
  ) async {
    final stateFuture = bloc.stream.firstWhere(
      (state) => state.status != UserStatus.loading,
    );

    bloc.add(event);

    return stateFuture;
  }

  setUp(() {
    repository = FakeUserRepository();
    bloc = RegisterUserBloc(RequestPublic(repository));
  });

  tearDown(() async {
    await bloc.close();
  });

  group('RegisterUserBloc initial state', () {
    test('should have correct initial state', () {
      expect(bloc.state.status, UserStatus.initial);
      expect(bloc.state.requestPublic, isFalse);
      expect(bloc.state.firstRegisterStatus, isFalse);
      expect(bloc.state.secondRegisterStatus, isFalse);
    });
  });

  group('RegistrationUserEvent', () {
    test('should emit success when requestPublic returns success', () async {
      final state = await dispatch(
        RegistrationUserEvent(email: 'test@example.com'),
      );

      expect(repository.requestPublicCallCount, 1);
      expect(repository.receivedEmail, 'test@example.com');

      expect(state.status, UserStatus.success);
      expect(state.requestPublic, isTrue);
    });

    test('should emit success with false requestPublic for other result',
        () async {
      repository.requestPublicResult = 'failed';

      final state = await dispatch(
        RegistrationUserEvent(email: 'test@example.com'),
      );

      expect(state.status, UserStatus.success);
      expect(state.requestPublic, isFalse);
    });

    test('should emit success with false requestPublic for null result',
        () async {
      repository.requestPublicResult = null;

      final state = await dispatch(
        RegistrationUserEvent(email: 'test@example.com'),
      );

      expect(state.status, UserStatus.success);
      expect(state.requestPublic, isFalse);
    });

    test('should emit error when requestPublic throws', () async {
      repository.shouldFail = true;

      final state = await dispatch(
        RegistrationUserEvent(email: 'test@example.com'),
      );

      expect(state.status, UserStatus.error);
      expect(repository.requestPublicCallCount, 0);
    });
  });
}

