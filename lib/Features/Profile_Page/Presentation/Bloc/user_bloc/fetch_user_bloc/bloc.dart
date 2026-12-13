
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/state.dart';
import '../../../../../Authentication_Page/Domain/useCases/get_current_user.dart';
import '../../../../../Authentication_Page/Domain/useCases/logout_user.dart';
import 'event.dart';

class FetchUserBloc extends Bloc<FetchUserEvent, FetchUserState> {
  final GetCurrentUser getCurrentUser;
  final LogoutUser logoutUser;

  FetchUserBloc({
    required this.getCurrentUser,
    required this.logoutUser,
  }) : super(FetchUserState.initial()) {
    on<GetCurrentUserEvent>(_mapGetCurrentUserEventToState);
    on<ExitAccountEvent>(_mapExitAccountEventToState);
  }

  Future<void> _mapGetCurrentUserEventToState(
      GetCurrentUserEvent event,
      Emitter<FetchUserState> emit,
      ) async {
    try {
      emit(state.copyWith(status: FetchUserStatus.loading));

      final currentUser = await getCurrentUser();

      emit(
        state.copyWith(
          status: FetchUserStatus.success,
          user: currentUser,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: FetchUserStatus.error));
    }
  }

  Future<void> _mapExitAccountEventToState(
      ExitAccountEvent event,
      Emitter<FetchUserState> emit,
      ) async {
    try {
      debugPrint('LOGOUT: handler started');

      emit(state.copyWith(status: FetchUserStatus.loading));
      debugPrint('LOGOUT: loading emitted');

      final isExit = await logoutUser();
      debugPrint('LOGOUT: use case completed: $isExit');

      if (!isExit) {
        emit(state.copyWith(status: FetchUserStatus.logoutFailed));
        debugPrint('LOGOUT: failure emitted');
        return;
      }

      emit(
        state.copyWith(
          status: FetchUserStatus.success,
          isExit: true,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('LOGOUT ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      emit(state.copyWith(status: FetchUserStatus.logoutFailed));
    }
  }
}
