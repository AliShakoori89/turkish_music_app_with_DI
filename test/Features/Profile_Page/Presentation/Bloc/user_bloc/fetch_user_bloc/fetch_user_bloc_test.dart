
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Authentication_Page/Domain/entities/user.dart';
import 'package:ritim/Features/Authentication_Page/Domain/repositories/user_repository.dart';
import 'package:ritim/Features/Authentication_Page/Domain/useCases/get_current_user.dart';
import 'package:ritim/Features/Authentication_Page/Domain/useCases/logout_user.dart';
import 'package:ritim/Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import 'package:ritim/Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/event.dart';
import 'package:ritim/Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/state.dart';

class FakeUserRepository implements UserRepository {
  final Set<String> failures = {};

  User currentUser = const User(
    id: 1,
    email: 'test@example.com',
    isAdmin: false,
    creationDate: '2026-01-01',
  );

  bool logoutResult = true;

  int getCurrentUserCalls = 0;
  int logoutCalls = 0;

  @override
  Future<User> getCurrentUser() async {
    getCurrentUserCalls++;

    if (failures.contains('getCurrentUser')) {
      throw Exception('Failed to get current user');
    }

    return currentUser;
  }

  @override
  Future<bool> removeAccessTokenValue() async {
    logoutCalls++;

    if (failures.contains('removeAccessTokenValue')) {
      throw Exception('Failed to logout');
    }

    return logoutResult;
  }

  @override
  Future<String?> requestPublic(String value) async {
    throw UnimplementedError();
  }

  @override
  Future<String?> firstStepLogin(String value) async {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> userExist(String value) async {
    throw UnimplementedError();
  }

  @override
  Future<String?> secondLogin(String value, String password) async {
    throw UnimplementedError();
  }

  @override
  Future<bool> saveUserInLocalStorage(User user) async {
    throw UnimplementedError();
  }

  @override
  Future<User> getUserInLocalStorage() async {
    throw UnimplementedError();
  }

  @override
  Future<void> savedAccessTokenValue(String accessToken) async {
    throw UnimplementedError();
  }

  @override
  Future<String?> getAccessTokenValue() async {
    throw UnimplementedError();
  }
}

void main() {
  late FakeUserRepository repository;
  late FetchUserBloc bloc;

  FetchUserBloc createBloc() {
    return FetchUserBloc(
      getCurrentUser: GetCurrentUser(repository),
      logoutUser: LogoutUser(repository),
    );
  }

  Future<FetchUserState> dispatch(FetchUserEvent event) {
    final stateFuture = bloc.stream.firstWhere(
          (state) => state.status != FetchUserStatus.loading,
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

  group('FetchUserBloc', () {
    test('initial state should be correct', () {
      expect(bloc.state.status, FetchUserStatus.initial);
      expect(bloc.state.user.email, isNull);
      expect(bloc.state.isExit, false);
    });

    group('GetCurrentUserEvent', () {
      test('should emit success with user when request succeeds', () async {
        final state = await dispatch(GetCurrentUserEvent());

        expect(state.status, FetchUserStatus.success);
        expect(state.user.email, 'test@example.com');
        expect(repository.getCurrentUserCalls, 1);
      });

      test('should emit error when request fails', () async {
        repository.failures.add('getCurrentUser');

        final state = await dispatch(GetCurrentUserEvent());

        expect(state.status, FetchUserStatus.error);
        expect(repository.getCurrentUserCalls, 1);
      });
    });

    group('ExitAccountEvent', () {
      test('should emit success with isExit true when logout succeeds',
              () async {
            repository.logoutResult = true;

            final state = await dispatch(ExitAccountEvent());

            expect(state.status, FetchUserStatus.success);
            expect(state.isExit, true);
            expect(repository.logoutCalls, 1);
          });

      test('should emit logoutFailed when logout returns false', () async {
        repository.logoutResult = false;

        final state = await dispatch(ExitAccountEvent());

        expect(state.status, FetchUserStatus.logoutFailed);
        expect(state.isExit, false);
        expect(repository.logoutCalls, 1);
      });

      test('should emit logoutFailed when logout fails', () async {
        repository.failures.add('removeAccessTokenValue');

        final state = await dispatch(ExitAccountEvent());

        expect(state.status, FetchUserStatus.logoutFailed);
        expect(state.isExit, false);
        expect(repository.logoutCalls, 1);
      });
    });
  });
}
