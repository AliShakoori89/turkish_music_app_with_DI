
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Domain/useCases/check_user_exist.dart';
import 'reg_user_event.dart';
import 'reg_user_state.dart';

class RegUserExistBloc extends Bloc<RegUserExistEvent, RegUserExistState> {
  final CheckUserExist checkUserExist;

  RegUserExistBloc(this.checkUserExist)
      : super(RegUserExistState.initial()) {
    on<CheckUserExistEvent>(_mapCheckUserExistEventToState);
  }

  Future<void> _mapCheckUserExistEventToState(
      CheckUserExistEvent event,
      Emitter<RegUserExistState> emit,
      ) async {
    try {
      emit(state.copyWith(status: RegUserExistStatus.loading));

      final userExist = await checkUserExist(event.email);

      emit(
        state.copyWith(
          status: RegUserExistStatus.success,
          userExist: userExist['message']?.toString() ?? '',
          userStatus: userExist['statusCode'] == 200,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: RegUserExistStatus.error));
    }
  }
}
