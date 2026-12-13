import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_loop_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_loop_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/state.dart';

import 'event.dart';

class LoopButtonStateBloc extends Bloc<LoopButtonEvent, LoopButtonState> {
  final GetLoopButtonState getLoopButtonState;
  final SetLoopButtonState setLoopButtonState;

  LoopButtonStateBloc({
    required this.getLoopButtonState,
    required this.setLoopButtonState,
  }) : super(LoopButtonState.initial()) {
    on<SetLoopButtonStateEvent>(_onSetLoopButtonState);
    on<GetLoopButtonStateEvent>(_onGetLoopButtonState);
  }

  Future<void> _onSetLoopButtonState(
      SetLoopButtonStateEvent event,
      Emitter<LoopButtonState> emit,
      ) async {
    try {
      emit(state.copyWith(status: LoopButtonStatus.loading));

      await setLoopButtonState(event.loopButtonState);

      emit(
        state.copyWith(
          status: LoopButtonStatus.success,
          loopButtonState: event.loopButtonState,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: LoopButtonStatus.error));
    }
  }

  Future<void> _onGetLoopButtonState(
      GetLoopButtonStateEvent event,
      Emitter<LoopButtonState> emit,
      ) async {
    try {
      emit(state.copyWith(status: LoopButtonStatus.loading));

      final value = await getLoopButtonState();

      emit(
        state.copyWith(
          status: LoopButtonStatus.success,
          loopButtonState: value,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: LoopButtonStatus.error));
    }
  }
}