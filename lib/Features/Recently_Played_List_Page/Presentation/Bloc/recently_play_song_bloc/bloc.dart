import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/event.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/state.dart';

import '../../../Domain/useCases/get_recently_played_songs.dart';
import '../../../Domain/useCases/save_recently_played_song.dart';

class RecentlyPlaySongBloc
    extends Bloc<RecentlyPlaySongEvent, RecentlyPlaySongState> {
  RecentlyPlaySongBloc({
    required this.recentlyPlaySongRepository,
    required this.getRecentlyPlayedSongs,
    required this.saveRecentlyPlayedSong,
  }) : super(RecentlyPlaySongState.initial()) {
    on<GetAllPlayedSongsEvent>(_mapGetAllSongsEventToState);
    on<SavePlayedSongIDToRecentlyPlayedEvent>(
      _mapSavePlaySongIDEventToState,
    );

    _repositorySubscription =
        recentlyPlaySongRepository.updateStream.listen((_) {
      if (!isClosed) add(GetAllPlayedSongsEvent());
    });
  }

  final RecentlyPlaySongRepository recentlyPlaySongRepository;
  final GetRecentlyPlayedSongs getRecentlyPlayedSongs;
  final SaveRecentlyPlayedSong saveRecentlyPlayedSong;

  StreamSubscription<void>? _repositorySubscription;

  Future<void> _mapGetAllSongsEventToState(
    GetAllPlayedSongsEvent event,
    Emitter<RecentlyPlaySongState> emit,
  ) async {
    try {
      emit(state.copyWith(status: RecentlyPlaySongStatus.loading));

      final allRecentlySongs = await getRecentlyPlayedSongs();

      emit(
        state.copyWith(
          status: RecentlyPlaySongStatus.success,
          allRecentlySongs: allRecentlySongs,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: RecentlyPlaySongStatus.error));
    }
  }

  Future<void> _mapSavePlaySongIDEventToState(
    SavePlayedSongIDToRecentlyPlayedEvent event,
    Emitter<RecentlyPlaySongState> emit,
  ) async {
    try {
      emit(state.copyWith(status: RecentlyPlaySongStatus.loading));

      await saveRecentlyPlayedSong(event.recentlyPlayedSongIdModel);

      emit(state.copyWith(status: RecentlyPlaySongStatus.success));
    } catch (_) {
      emit(state.copyWith(status: RecentlyPlaySongStatus.error));
    }
  }

  @override
  Future<void> close() async {
    await _repositorySubscription?.cancel();
    await super.close();
  }
}
