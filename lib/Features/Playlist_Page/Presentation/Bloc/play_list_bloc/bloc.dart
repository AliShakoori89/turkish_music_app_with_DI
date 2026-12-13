import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/add_music_id_to_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/add_to_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/get_music_from_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/is_music_in_playlist.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/remove_from_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/remove_music_id_from_list.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/state.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';

class PlaylistBloc extends Bloc<PlayListEvent, PlaylistState> {
  final AddToPlayList addToPlayList;
  final RemoveFromPlayList removeFromPlayList;
  final GetMusicFromPlayList getMusicFromPlayList;
  final AddMusicIDToList addMusicIDToList;
  final RemoveMusicIDFromList removeMusicIDFromList;
  final IsMusicInPlaylist isMusicInPlaylist;

  PlaylistBloc({
    required this.addToPlayList,
    required this.removeFromPlayList,
    required this.getMusicFromPlayList,
    required this.addMusicIDToList,
    required this.removeMusicIDFromList,
    required this.isMusicInPlaylist,
  }) : super(PlaylistState.initial()) {
    on<AddMusicToPlaylistEvent>(_mapAddMusicToPlaylistEventToState);
    on<RemoveMusicFromPlaylistEvent>(_mapRemoveMusicFromPlaylistEventToState);
    on<GetAllMusicInPlaylistEvent>(_mapGetAllMusicInPlaylistEventToState);
    on<SaveSongIDEvent>(_mapSaveSongIDEventToState);
    on<RemoveSongIDEvent>(_mapRemoveSongIDEventToState);
    on<SearchSongIDEvent>(_mapSearchSongIDEventToState);
  }

  void _mapAddMusicToPlaylistEventToState(
    AddMusicToPlaylistEvent event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      await addToPlayList(event.songID);
      await addMusicIDToList(event.songID);
      final List<PlaylistSongEntity> playlistSongs =
          await getMusicFromPlayList();
      final bool isFavorite = await isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          playlistSongs: playlistSongs,
          isFavorite: isFavorite,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapRemoveMusicFromPlaylistEventToState(
    RemoveMusicFromPlaylistEvent event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      await removeFromPlayList(event.songID);
      await removeMusicIDFromList(event.songID);
      final List<PlaylistSongEntity> playlistSongs =
          await getMusicFromPlayList();
      final bool isFavorite = await isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          playlistSongs: playlistSongs,
          isFavorite: isFavorite,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapGetAllMusicInPlaylistEventToState(
    GetAllMusicInPlaylistEvent event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      final List<PlaylistSongEntity> playlistSongs =
          await getMusicFromPlayList();

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          playlistSongs: playlistSongs,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapSaveSongIDEventToState(
    SaveSongIDEvent event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      await addMusicIDToList(event.songID);
      final bool isFavorite = await isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          isFavorite: isFavorite,
          status: PlayListStatus.success,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapRemoveSongIDEventToState(
    RemoveSongIDEvent event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      await removeMusicIDFromList(event.songID);
      final bool isFavorite = await isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          isFavorite: isFavorite,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapSearchSongIDEventToState(
    SearchSongIDEvent event,
    Emitter<PlaylistState> emit,
  ) async {
    try {
      final bool isFavorite = await isMusicInPlaylist(event.songID);
      emit(
        state.copyWith(
          status: PlayListStatus.success,
          isFavorite: isFavorite,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }
}
