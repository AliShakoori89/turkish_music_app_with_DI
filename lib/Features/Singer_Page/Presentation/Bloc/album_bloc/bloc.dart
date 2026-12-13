import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/state.dart';

import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/event.dart';
import '../../../Domain/useCases/get_all_albums.dart';
import '../../../Domain/useCases/get_singer_all_albums.dart';
import '../../../Domain/useCases/get_album_all_songs.dart';
import 'event.dart';

class AlbumBloc extends Bloc<AlbumEvent, AlbumState> {
  final GetAllAlbums getAllAlbums;
  final GetSingerAllAlbums getSingerAllAlbums;
  final GetAlbumAllSongs getAlbumAllSongs;

  int _searchRequestId = 0;

  AlbumBloc({
    required this.getAllAlbums,
    required this.getSingerAllAlbums,
    required this.getAlbumAllSongs,
  }) : super(AlbumState.initial()) {
    on<GetAllAlbumEvent>(_mapGetAllAlbumEventToState);
    on<ClearAlbumSearchEvent>(_mapClearAlbumSearchEventToState);
    on<GetSingerAllAlbumEvent>(_mapGetSingerAllAlbumEventToState);
    on<GetAlbumAllSongsEvent>(_mapGetAlbumAllSongsEventToState);
    on<ResetAlbumStateEvent>(_mapResetAlbumStateEventToState);
  }

  void _mapResetAlbumStateEventToState(
    ResetAlbumStateEvent event,
    Emitter<AlbumState> emit,
  ) {
    _searchRequestId++;
    emit(AlbumState.initial());
  }

  Future<void> _mapGetAllAlbumEventToState(
    GetAllAlbumEvent event,
    Emitter<AlbumState> emit,
  ) async {
    final requestId = ++_searchRequestId;

    try {
      emit(state.copyWith(searchStatus: AlbumStatus.loading));

      final allAlbum = await getAllAlbums(event.char);

      // Ignore responses belonging to older search requests.
      if (requestId != _searchRequestId || emit.isDone) return;

      emit(
        state.copyWith(
          searchStatus: AlbumStatus.success,
          allAlbum: allAlbum,
        ),
      );
    } catch (_) {
      if (requestId != _searchRequestId || emit.isDone) return;

      emit(state.copyWith(searchStatus: AlbumStatus.error));
    }
  }

  void _mapClearAlbumSearchEventToState(
    ClearAlbumSearchEvent event,
    Emitter<AlbumState> emit,
  ) {
    // Invalidate any search request that is still running.
    _searchRequestId++;

    emit(
      state.copyWith(
        searchStatus: AlbumStatus.initial,
        allAlbum: const [],
      ),
    );
  }

  Future<void> _mapGetSingerAllAlbumEventToState(
    GetSingerAllAlbumEvent event,
    Emitter<AlbumState> emit,
  ) async {
    try {
      emit(state.copyWith(status: AlbumStatus.loading));

      final singerAllAlbum = await getSingerAllAlbums(event.id);

      if (emit.isDone) return;

      emit(
        state.copyWith(
          status: AlbumStatus.success,
          singerAllAlbum: singerAllAlbum,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;

      emit(state.copyWith(status: AlbumStatus.error));
    }
  }

  Future<void> _mapGetAlbumAllSongsEventToState(
    GetAlbumAllSongsEvent event,
    Emitter<AlbumState> emit,
  ) async {
    try {
      emit(state.copyWith(status: AlbumStatus.loading));

      final albumAllSongs = await getAlbumAllSongs(event.albumId);

      if (emit.isDone) return;

      event.playButtonStateBloc.add(
        SetPlayButtonStateEvent(playButtonState: true),
      );

      emit(
        state.copyWith(
          status: AlbumStatus.success,
          albumAllSongs: albumAllSongs,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;

      emit(state.copyWith(status: AlbumStatus.error));
    }
  }
}
