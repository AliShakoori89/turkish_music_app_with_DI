import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Song_Page/Domain/entities/song_entity.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/state.dart';
import '../../../Domain/entities/song_details_entity.dart';
import '../../../Domain/repositories/song_repository.dart';
import 'event.dart';

class SongBloc extends Bloc<SongEvent, SongState> {
  final SongRepository songRepo;

  int _searchRequestId = 0;

  SongBloc(this.songRepo) : super(SongState.initial()) {
    on<FetchAllSongsEvent>(_mapFetchAllSongsEventToState);
    on<ClearSongSearchEvent>(_mapClearSongSearchEventToState);
    on<FetchSongEvent>(_mapFetchSongEventToState);
  }

  Future<void> _mapFetchAllSongsEventToState(
    FetchAllSongsEvent event,
    Emitter<SongState> emit,
  ) async {
    final requestId = ++_searchRequestId;

    try {
      emit(state.copyWith(searchStatus: SongStatus.loading));

      final List<SongEntity> allSongs =
          await songRepo.getAllSongs(event.char);

      if (requestId != _searchRequestId || emit.isDone) return;

      emit(
        state.copyWith(
          searchStatus: SongStatus.success,
          allSongList: allSongs,
        ),
      );
    } catch (_) {
      if (requestId != _searchRequestId || emit.isDone) return;

      emit(state.copyWith(searchStatus: SongStatus.error));
    }
  }

  void _mapClearSongSearchEventToState(
    ClearSongSearchEvent event,
    Emitter<SongState> emit,
  ) {
    _searchRequestId++;

    emit(
      state.copyWith(
        searchStatus: SongStatus.initial,
        allSongList: const [],
      ),
    );
  }

  Future<void> _mapFetchSongEventToState(
    FetchSongEvent event,
    Emitter<SongState> emit,
  ) async {
    try {
      final SongDetailsEntity song =
          await songRepo.getSongByID(event.songID);

      if (emit.isDone) return;

      emit(
        state.copyWith(
          status: SongStatus.success,
          song: song,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;

      emit(state.copyWith(status: SongStatus.error));
    }
  }
}

