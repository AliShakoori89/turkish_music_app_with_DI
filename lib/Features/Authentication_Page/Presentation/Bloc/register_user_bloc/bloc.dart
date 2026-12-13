
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Domain/useCases/request_public.dart';
import 'event.dart';
import 'state.dart';

class RegisterUserBloc
    extends Bloc<RegistrationUserEvent, RegisterUserState> {
  final RequestPublic requestPublic;

  RegisterUserBloc(this.requestPublic)
      : super(RegisterUserState.initial()) {
    on<RegistrationUserEvent>(_mapRegisterUserEventToState);
  }

  Future<void> _mapRegisterUserEventToState(
      RegistrationUserEvent event,
      Emitter<RegisterUserState> emit,
      ) async {
    try {
      emit(state.copyWith(status: UserStatus.loading));

      final result = await requestPublic(event.email);

      emit(
        state.copyWith(
          status: UserStatus.success,
          requestPublic: result == 'success',
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: UserStatus.error));
    }
  }
}
