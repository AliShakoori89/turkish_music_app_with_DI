import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_play_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_play_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/state.dart';

import 'event.dart';

class PlayButtonStateBloc extends Bloc<PlayButtonEvent, PlayButtonState> {
  final GetPlayButtonState getPlayButtonState;
  final SetPlayButtonState setPlayButtonState;

  PlayButtonStateBloc({
    required this.getPlayButtonState,
    required this.setPlayButtonState,
  }) : super(PlayButtonState.initial()) {
    on<SetPlayButtonStateEvent>(_onSetPlayButtonState);
    on<GetPlayButtonStateEvent>(_onGetPlayButtonState);
  }

  Future<void> _onSetPlayButtonState(
      SetPlayButtonStateEvent event,
      Emitter<PlayButtonState> emit,
      ) async {
    try {
      emit(state.copyWith(status: PlayButtonStatus.loading));

      await setPlayButtonState(event.playButtonState);

      emit(
        state.copyWith(
          status: PlayButtonStatus.success,
          playButtonState: event.playButtonState,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayButtonStatus.error));
    }
  }

  Future<void> _onGetPlayButtonState(
      GetPlayButtonStateEvent event,
      Emitter<PlayButtonState> emit,
      ) async {
    try {
      emit(state.copyWith(status: PlayButtonStatus.loading));

      final value = await getPlayButtonState();

      emit(
        state.copyWith(
          status: PlayButtonStatus.success,
          playButtonState: value,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayButtonStatus.error));
    }
  }
}