
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_bloc/state.dart';
import '../../../Domain/useCases/first_step_login.dart';
import '../../../Domain/useCases/second_step_login.dart';
import 'event.dart';

class LoginUserBloc extends Bloc<LoginUserEvent, LoginUserState> {
  final FirstStepLogin firstStepLogin;
  final SecondStepLogin secondStepLogin;

  LoginUserBloc({
    required this.firstStepLogin,
    required this.secondStepLogin,
  }) : super(LoginUserState.initial()) {
    on<FirstLoginEvent>(_mapFirstLoginEventToState);
    on<SecondLoginEvent>(_mapSecondLoginEventToState);
  }

  Future<void> _mapFirstLoginEventToState(
      FirstLoginEvent event,
      Emitter<LoginUserState> emit,
      ) async {
    try {
      emit(state.copyWith(status: UserStatus.loading));

      final firstLoginStatus = await firstStepLogin(event.email);

      emit(
        state.copyWith(
          status: UserStatus.success,
          firstLoginStatus: firstLoginStatus == 'success',
          firstLoginMessage: firstLoginStatus,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: UserStatus.error));
    }
  }

  Future<void> _mapSecondLoginEventToState(
      SecondLoginEvent event,
      Emitter<LoginUserState> emit,
      ) async {
    try {
      emit(state.copyWith(status: UserStatus.loading));

      final secondLoginStatus = await secondStepLogin(
        event.email,
        event.verificationToken,
      );

      emit(
        state.copyWith(
          status: UserStatus.success,
          secondRegisterStatus: secondLoginStatus == 'success',
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: UserStatus.error));
    }
  }
}
