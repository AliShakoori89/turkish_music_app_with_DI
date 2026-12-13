import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_play_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_play_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/event.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/state.dart';

class FakePlayButtonStateRepository
    implements PlayButtonStateRepository {
  bool value = true;
  bool shouldThrowOnGet = false;
  bool shouldThrowOnSet = false;

  @override
  Future<bool> getPlayButtonState() async {
    if (shouldThrowOnGet) {
      throw Exception('Get play state failed');
    }

    return value;
  }

  @override
  Future<void> setPlayButtonState(bool value) async {
    if (shouldThrowOnSet) {
      throw Exception('Set play state failed');
    }

    this.value = value;
  }
}

void main() {
  late FakePlayButtonStateRepository repository;
  late PlayButtonStateBloc bloc;

  setUp(() {
    repository = FakePlayButtonStateRepository();

    bloc = PlayButtonStateBloc(
      getPlayButtonState: GetPlayButtonState(repository),
      setPlayButtonState: SetPlayButtonState(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('initial state has true play button value', () {
    expect(
      bloc.state,
      PlayButtonState.initial(),
    );
  });

  test('gets play button state successfully', () async {
    repository.value = false;

    bloc.add(GetPlayButtonStateEvent());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        PlayButtonState(
          status: PlayButtonStatus.loading,
          playButtonState: true,
        ),
        PlayButtonState(
          status: PlayButtonStatus.success,
          playButtonState: false,
        ),
      ]),
    );
  });

  test('sets play button state to false successfully', () async {
    bloc.add(SetPlayButtonStateEvent(playButtonState: false));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        PlayButtonState(
          status: PlayButtonStatus.loading,
          playButtonState: true,
        ),
        PlayButtonState(
          status: PlayButtonStatus.success,
          playButtonState: false,
        ),
      ]),
    );

    expect(repository.value, false);
  });

  test('sets play button state to true successfully', () async {
    bloc.add(SetPlayButtonStateEvent(playButtonState: true));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        PlayButtonState(
          status: PlayButtonStatus.loading,
          playButtonState: true,
        ),
        PlayButtonState(
          status: PlayButtonStatus.success,
          playButtonState: true,
        ),
      ]),
    );

    expect(repository.value, true);
  });

  test('emits error when getting play button state fails', () async {
    repository.shouldThrowOnGet = true;

    bloc.add(GetPlayButtonStateEvent());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        PlayButtonState(
          status: PlayButtonStatus.loading,
          playButtonState: true,
        ),
        PlayButtonState(
          status: PlayButtonStatus.error,
          playButtonState: true,
        ),
      ]),
    );
  });

  test('emits error when setting play button state fails', () async {
    repository.shouldThrowOnSet = true;

    bloc.add(SetPlayButtonStateEvent(playButtonState: false));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        PlayButtonState(
          status: PlayButtonStatus.loading,
          playButtonState: true,
        ),
        PlayButtonState(
          status: PlayButtonStatus.error,
          playButtonState: true,
        ),
      ]),
    );
  });
}