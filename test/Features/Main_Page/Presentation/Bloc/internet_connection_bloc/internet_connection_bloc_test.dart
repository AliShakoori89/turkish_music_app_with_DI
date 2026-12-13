import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Main_Page/Domain/repositories/internet_connection_repository.dart';
import 'package:ritim/Features/Main_Page/Domain/useCases/check_internet_connection.dart';
import 'package:ritim/Features/Main_Page/Presentation/Bloc/internet_connection_bloc/bloc.dart';
import 'package:ritim/Features/Main_Page/Presentation/Bloc/internet_connection_bloc/event.dart';
import 'package:ritim/Features/Main_Page/Presentation/Bloc/internet_connection_bloc/state.dart';

class FakeInternetConnectionRepository implements InternetConnectionRepository {
  FakeInternetConnectionRepository({
    required this.result,
    this.shouldThrow = false,
  });

  final bool result;
  final bool shouldThrow;

  @override
  Future<bool> checkInternetConnection() async {
    if (shouldThrow) {
      throw Exception('Connection check failed');
    }

    return result;
  }
}

void main() {
  group('InternetConnectionBloc', () {
    late InternetConnectionBloc bloc;

    InternetConnectionBloc createBloc({
      required bool result,
      bool shouldThrow = false,
    }) {
      final repository = FakeInternetConnectionRepository(
        result: result,
        shouldThrow: shouldThrow,
      );

      return InternetConnectionBloc(
        CheckInternetConnection(repository),
      );
    }

    test('should have correct initial state', () async {
      bloc = createBloc(result: true);

      expect(
        bloc.state,
        InternetConnectionState.initial(),
      );

      expect(bloc.state.status, InternetConnectionStatus.initial);
      expect(bloc.state.internetConnectionStatus, isFalse);

      await bloc.close();
    });

    test('should emit loading then success when internet is available',
        () async {
      bloc = createBloc(result: true);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InternetConnectionState>()
              .having((state) => state.status, 'status',
                  InternetConnectionStatus.loading)
              .having((state) => state.internetConnectionStatus,
                  'internetConnectionStatus', false),
          isA<InternetConnectionState>()
              .having((state) => state.status, 'status',
                  InternetConnectionStatus.success)
              .having((state) => state.internetConnectionStatus,
                  'internetConnectionStatus', true),
        ]),
      );

      bloc.add(CheckInternetConnectionEvent());

      await expectation;
      await bloc.close();
    });

    test('should emit loading then success when internet is unavailable',
        () async {
      bloc = createBloc(result: false);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InternetConnectionState>().having((state) => state.status,
              'status', InternetConnectionStatus.loading),
          isA<InternetConnectionState>()
              .having((state) => state.status, 'status',
                  InternetConnectionStatus.success)
              .having((state) => state.internetConnectionStatus,
                  'internetConnectionStatus', false),
        ]),
      );

      bloc.add(CheckInternetConnectionEvent());

      await expectation;
      await bloc.close();
    });

    test('should emit loading then error when repository throws', () async {
      bloc = createBloc(
        result: false,
        shouldThrow: true,
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InternetConnectionState>().having((state) => state.status,
              'status', InternetConnectionStatus.loading),
          isA<InternetConnectionState>()
              .having((state) => state.status, 'status',
                  InternetConnectionStatus.error)
              .having((state) => state.internetConnectionStatus,
                  'internetConnectionStatus', false),
        ]),
      );

      bloc.add(CheckInternetConnectionEvent());

      await expectation;
      await bloc.close();
    });
  });
}
