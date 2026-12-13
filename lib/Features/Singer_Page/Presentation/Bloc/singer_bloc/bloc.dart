import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Domain/entities/singer_entity.dart';
import '../../../Domain/useCases/get_all_singers.dart';
import '../../../Domain/useCases/get_all_singer_names.dart';
import '../../../Domain/useCases/get_famous_singers.dart';
import 'event.dart';
import 'state.dart';

class SingerBloc extends Bloc<SingerEvent, SingerState> {
  final GetFamousSingers getFamousSingers;
  final GetAllSingers getAllSingers;
  final GetAllSingerNames getAllSingerNames;

  SingerBloc({
    required this.getFamousSingers,
    required this.getAllSingers,
    required this.getAllSingerNames,
  }) : super(SingerState.initial()) {
    on<GetFamousSingerEvent>(_mapGetFamousSingerEventToState);
    on<GetAllSingerEvent>(_mapGetAllSingerEventToState);
    on<GetAllSingerNameEvent>(_mapGetAllSingerNameEventToState);
  }

  Future<void> _mapGetFamousSingerEventToState(
    GetFamousSingerEvent event,
    Emitter<SingerState> emit,
  ) async {
    try {
      emit(state.copyWith(status: SingerStatus.loading));

      final List<SingerEntity> famousSinger = await getFamousSingers();

      emit(
        state.copyWith(
          status: SingerStatus.success,
          famousSinger: famousSinger,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: SingerStatus.error));
    }
  }

  Future<void> _mapGetAllSingerEventToState(
    GetAllSingerEvent event,
    Emitter<SingerState> emit,
  ) async {
    try {
      emit(state.copyWith(status: SingerStatus.loading));

      final List<SingerEntity> allSinger = await getAllSingers();

      emit(
        state.copyWith(
          status: SingerStatus.success,
          allSinger: allSinger,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: SingerStatus.error));
    }
  }

  Future<void> _mapGetAllSingerNameEventToState(
    GetAllSingerNameEvent event,
    Emitter<SingerState> emit,
  ) async {
    try {
      emit(state.copyWith(status: SingerStatus.loading));

      final List<String> allSingerName = await getAllSingerNames();

      emit(
        state.copyWith(
          status: SingerStatus.success,
          allSingerName: allSingerName,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: SingerStatus.error));
    }
  }
}
