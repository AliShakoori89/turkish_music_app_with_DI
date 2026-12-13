import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ritim/Features/New_Song_Page/Domain/useCases/get_all_new_songs.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/event.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/state.dart';

class NewSongBloc extends Bloc<NewSongEvent, NewSongState> {
  final GetAllNewSongs _getAllNewSongs;

  NewSongBloc(this._getAllNewSongs) : super(NewSongState.initial()) {
    on<GetNewSongEvent>(_mapGetNewMusicEventToState);
    on<GetAllNewSongEvent>(_mapGetAllNewMusicEventToState);
  }

  Future<void> _mapGetNewMusicEventToState(
    GetNewSongEvent event,
    Emitter<NewSongState> emit,
  ) async {
    try {
      emit(state.copyWith(status: NewSongStatus.loading));

      final newMusic = await _getAllNewSongs();

      emit(
        state.copyWith(
          status: NewSongStatus.success,
          newMusic: newMusic,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: NewSongStatus.error));
    }
  }

  Future<void> _mapGetAllNewMusicEventToState(
    GetAllNewSongEvent event,
    Emitter<NewSongState> emit,
  ) async {
    try {
      emit(state.copyWith(status: NewSongStatus.loading));

      final allNewMusic = await _getAllNewSongs();

      emit(
        state.copyWith(
          status: NewSongStatus.success,
          allNewSong: allNewMusic,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: NewSongStatus.error));
    }
  }
}
