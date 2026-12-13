import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_loop_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_loop_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/bloc.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/event.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/state.dart';

class FakeLoopButtonStateRepository
    implements LoopButtonStateRepository {
  bool value = false;
  bool shouldThrowOnGet = false;
  bool shouldThrowOnSet = false;

  @override
  Future<bool> getLoopButtonState() async {
    if (shouldThrowOnGet) {
      throw Exception('Get loop state failed');
    }

    return value;
  }

  @override
  Future<void> setLoopButtonState(bool value) async {
    if (shouldThrowOnSet) {
      throw Exception('Set loop state failed');
    }

    this.value = value;
  }
}

void main() {
  late FakeLoopButtonStateRepository repository;
  late LoopButtonStateBloc bloc;

  setUp(() {
    repository = FakeLoopButtonStateRepository();

    bloc = LoopButtonStateBloc(
      getLoopButtonState: GetLoopButtonState(repository),
      setLoopButtonState: SetLoopButtonState(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('initial state has false loop button value', () {
    expect(
      bloc.state,
      LoopButtonState.initial(),
    );
  });

  test('gets loop button state successfully', () async {
    repository.value = true;

    bloc.add(GetLoopButtonStateEvent());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        LoopButtonState(
          status: LoopButtonStatus.loading,
          loopButtonState: false,
        ),
        LoopButtonState(
          status: LoopButtonStatus.success,
          loopButtonState: true,
        ),
      ]),
    );
  });

  test('sets loop button state to true successfully', () async {
    bloc.add(SetLoopButtonStateEvent(loopButtonState: true));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        LoopButtonState(
          status: LoopButtonStatus.loading,
          loopButtonState: false,
        ),
        LoopButtonState(
          status: LoopButtonStatus.success,
          loopButtonState: true,
        ),
      ]),
    );

    expect(repository.value, true);
  });

  test('sets loop button state to false successfully', () async {
    repository.value = true;

    bloc.add(SetLoopButtonStateEvent(loopButtonState: false));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        LoopButtonState(
          status: LoopButtonStatus.loading,
          loopButtonState: false,
        ),
        LoopButtonState(
          status: LoopButtonStatus.success,
          loopButtonState: false,
        ),
      ]),
    );

    expect(repository.value, false);
  });

  test('emits error when getting loop button state fails', () async {
    repository.shouldThrowOnGet = true;

    bloc.add(GetLoopButtonStateEvent());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        LoopButtonState(
          status: LoopButtonStatus.loading,
          loopButtonState: false,
        ),
        LoopButtonState(
          status: LoopButtonStatus.error,
          loopButtonState: false,
        ),
      ]),
    );
  });

  test('emits error when setting loop button state fails', () async {
    repository.shouldThrowOnSet = true;

    bloc.add(SetLoopButtonStateEvent(loopButtonState: true));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        LoopButtonState(
          status: LoopButtonStatus.loading,
          loopButtonState: false,
        ),
        LoopButtonState(
          status: LoopButtonStatus.error,
          loopButtonState: false,
        ),
      ]),
    );
  });
}