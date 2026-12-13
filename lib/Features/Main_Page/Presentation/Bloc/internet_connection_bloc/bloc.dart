import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Main_Page/Domain/useCases/check_internet_connection.dart';
import 'package:ritim/Features/Main_Page/Presentation/Bloc/internet_connection_bloc/state.dart';

import 'event.dart';

class InternetConnectionBloc
    extends Bloc<InternetConnectionEvent, InternetConnectionState> {
  final CheckInternetConnection checkInternetConnection;

  InternetConnectionBloc(this.checkInternetConnection)
      : super(InternetConnectionState.initial()) {
    on<CheckInternetConnectionEvent>(_mapCheckInternetConnectionEventToState);
  }

  Future<void> _mapCheckInternetConnectionEventToState(
    CheckInternetConnectionEvent event,
    Emitter<InternetConnectionState> emit,
  ) async {
    try {
      emit(state.copyWith(status: InternetConnectionStatus.loading));

      final onlineMode = await checkInternetConnection();

      emit(
        state.copyWith(
          status: InternetConnectionStatus.success,
          internetConnectionStatus: onlineMode,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: InternetConnectionStatus.error));
    }
  }
}
