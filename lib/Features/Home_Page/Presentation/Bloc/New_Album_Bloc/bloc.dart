
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Home_Page/Domain/entities/new_album_entity.dart';
import 'package:ritim/Features/Home_Page/Domain/useCases/get_new_album.dart';
import 'package:ritim/Features/Home_Page/Presentation/Bloc/New_Album_Bloc/state.dart';

import 'event.dart';

class NewAlbumBloc extends Bloc<NewAlbumEvent, NewAlbumState> {
  final GetNewAlbum getNewAlbum;

  NewAlbumBloc(this.getNewAlbum) : super(NewAlbumState.initial()) {
    on<GetNewAlbumEvent>(_mapGetNewAlbumEventToState);
  }

  Future<void> _mapGetNewAlbumEventToState(
      GetNewAlbumEvent event,
      Emitter<NewAlbumState> emit,
      ) async {
    try {
      emit(state.copyWith(status: NewAlbumStatus.loading));

      final List<NewAlbumEntity> newAlbum = await getNewAlbum();

      emit(
        state.copyWith(
          status: NewAlbumStatus.success,
          newAlbum: newAlbum,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: NewAlbumStatus.error));
    }
  }
}
