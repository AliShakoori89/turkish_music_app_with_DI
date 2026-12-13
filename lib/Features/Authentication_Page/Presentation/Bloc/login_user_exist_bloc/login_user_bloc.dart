
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Domain/useCases/check_user_exist.dart';
import 'login_user_event.dart';
import 'login_user_state.dart';

class LoginUserExistBloc
    extends Bloc<LoginUserExistEvent, LoginUserExistState> {
  final CheckUserExist checkUserExist;

  LoginUserExistBloc(this.checkUserExist)
      : super(LoginUserExistState.initial()) {
    on<CheckUserExistEvent>(_mapCheckUserExistEventToState);
  }

  Future<void> _mapCheckUserExistEventToState(
      CheckUserExistEvent event,
      Emitter<LoginUserExistState> emit,
      ) async {
    try {
      emit(state.copyWith(status: LoginUserExistStatus.loading));

      final userExist = await checkUserExist(event.email);

      emit(
        state.copyWith(
          status: LoginUserExistStatus.success,
          userExist: userExist['message']?.toString() ?? '',
          userStatus: userExist['statusCode'] == 200,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: LoginUserExistStatus.error));
    }
  }
}
