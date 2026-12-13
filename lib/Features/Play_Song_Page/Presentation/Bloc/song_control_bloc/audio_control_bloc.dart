import 'dart:async';
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../Core/Utils/helpers/audio_handler.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import '../../../Domain/mini_playing_container_repository.dart';
import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import '../../../Data/mini_player_model.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';
import 'package:ritim/Features/Play_Song_Page/Data/song_model.dart';
import '../play_button_state_bloc/bloc.dart';
import '../play_button_state_bloc/event.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';
import '../../../Domain/entities/current_song_entity.dart';
import '../../../Domain/useCases/save_current_song.dart';

part 'audio_control_event.dart';
part 'audio_control_state.dart';

enum SongControlStatus { play, pause }

class AudioControlBloc extends Bloc<AudioControlEvent, AudioControlState> {
  List<MediaItem> queue = [];

  List<AlbumDataMusicModel>? _currentAlbum;
  final SaveCurrentSong saveCurrentSong;
  double currentSongIndex = 0;

  final SaveRecentlyPlayedSong saveRecentlyPlayedSong;
  final MiniPlayerRepo miniPlayerRepo;
  final MyAudioHandler audioHandler;

  SongDataModel? _currentSelectedSong;
  SongDataModel? get currentSelectedSong => _currentSelectedSong;
  Stream<Duration> get positionStream =>
      audioHandler.playbackState.map((state) => state.position).distinct();

  StreamSubscription? _audioStream;
  MediaItem? _currentMediaItem;
  bool _isHandlingCompletion = false;

  AudioControlBloc({
    required this.audioHandler,
    required this.saveRecentlyPlayedSong,
    required this.miniPlayerRepo,
    required this.saveCurrentSong,
  }) : super(AudioControlInitial()) {
    _audioStream = audioHandler.playbackState.listen((playbackState) async {
      if (playbackState.processingState == AudioProcessingState.completed) {
        if (kDebugMode) {
          print("playbackState.toString()");
          print(playbackState.repeatMode.toString());
          print("playbackState.toString()");
        }

        // if (playbackState.repeatMode == AudioServiceRepeatMode.none){
        if (_isHandlingCompletion) return;
        _isHandlingCompletion = true;
        add(SongCompletedEvent());

        // Ø¨Ø¹Ø¯ Ø§Ø² ÛŒÚ© Ù„Ø­Ø¸Ù‡ Ø§Ø¬Ø§Ø²Ù‡ Ø¨Ø¯Ù‡ Ø¯ÙˆØ¨Ø§Ø±Ù‡ Ø§Ø¬Ø±Ø§ Ø¨Ø´Ù‡
        await Future.delayed(const Duration(milliseconds: 300));
        _isHandlingCompletion = false;
        // }else{
        //     await audioHandler.seek(Duration.zero);
        //     await audioHandler.play();
        //     return;
        //   }
      }
    });

    on<PlaySongEvent>((event, emit) async {
      _currentSelectedSong = event.currentSong;
      _currentAlbum = event.currentAlbum;
      await _playCurrentSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<PlaySelectedSongEvent>((event, emit) async {
      _currentSelectedSong = event.currentSong;
      _currentAlbum = event.currentAlbum;
      await _playCurrentSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
      event.playlistBloc
          .add(SearchSongIDEvent(songID: _currentSelectedSong!.id!));
      event.playButtonStateBloc
          .add(SetPlayButtonStateEvent(playButtonState: true));
    });

    on<PauseSongEvent>((event, emit) async {
      await audioHandler.pause();
    });

    on<RepeatSongEvent>((event, emit) async {
      await audioHandler
          .setRepeatMode(AudioServiceRepeatMode.one); // Ø­Ø§Ù„Øª ØªÚ©Ø±Ø§Ø± ÛŒÚ© Ø¢Ù‡Ù†Ú¯
    });

    on<ResumeSongEvent>((event, emit) async {
      await audioHandler.play();
    });

    on<StopRepeatingEvent>((event, emit) async {
      await audioHandler.setRepeatMode(AudioServiceRepeatMode.none);
    });

    on<InitialSongEvent>((event, emit) async {
      emit(AudioControlInitial());
    });

    on<SongCompletedEvent>((event, emit) async {
      await _playNextSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<PlayNextSongEvent>((event, emit) async {
      _currentAlbum = event.currentAlbum;
      await _playNextSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
      event.playlistBloc
          .add(SearchSongIDEvent(songID: _currentSelectedSong!.id!));
      event.playButtonStateBloc
          .add(SetPlayButtonStateEvent(playButtonState: true));
    });

    on<PlayNextLocalSongEvent>((event, emit) async {
      await _playNextSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<PlayPreviousSongEvent>((event, emit) async {
      _currentAlbum = event.currentAlbum;
      await _playPreviousSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
      event.playlistBloc
          .add(SearchSongIDEvent(songID: _currentSelectedSong!.id!));
      event.playButtonStateBloc
          .add(SetPlayButtonStateEvent(playButtonState: true));
    });

    on<PlayPreviousLocalSongEvent>((event, emit) async {
      await _playPreviousSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<AudioPlayDisposeEvent>((event, emit) async {
      await audioHandler.stop();
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });
  }

  Future<void> _playNextSong(Emitter<AudioControlState> emit) async {
    if (_currentAlbum != null && _currentSelectedSong != null) {
      late int? currentIndex =
          _getCurrentSongIndex(_currentAlbum!, _currentSelectedSong!);
      if (currentIndex! < _currentAlbum!.length - 1) {
        final nextSong = _currentAlbum![currentIndex + 1];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
      } else {
        currentIndex = 0;
        final nextSong = _currentAlbum![currentIndex];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
      }

      await _playCurrentSong(emit);
      await saveCurrentSong(
        CurrentSongEntity(
          songId: _currentSelectedSong!.id!,
          albumId: _currentSelectedSong!.albumId ?? 0,
        ),
      );
    }
  }

  Future<void> _playPreviousSong(Emitter<AudioControlState> emit) async {
    if (_currentAlbum != null && _currentSelectedSong != null) {
      late int? currentIndex =
          _getCurrentSongIndex(_currentAlbum!, _currentSelectedSong!);
      if (currentIndex! > 0) {
        final nextSong = _currentAlbum![currentIndex - 1];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
      } else {
        currentIndex = _currentAlbum!.length - 1;
        final nextSong = _currentAlbum![currentIndex];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
      }

      await _playCurrentSong(emit);
      await saveCurrentSong(
        CurrentSongEntity(
          songId: _currentSelectedSong!.id!,
          albumId: _currentSelectedSong!.albumId ?? 0,
        ),
      );
    }
  }

  Future<void> _playCurrentSong(Emitter<AudioControlState> emit) async {
    if (_currentSelectedSong == null) return;

    // Ø°Ø®ÛŒØ±Ù‡ Ø¯Ø± Recently Played
    await saveRecentlyPlayedSong(
      RecentlyPlayedSongEntity(
        id: _currentSelectedSong!.id,
        singerName: _currentSelectedSong!.singerName,
        albumId: _currentSelectedSong!.albumId,
        minute: _currentSelectedSong!.minute,
        fileSource: _currentSelectedSong!.fileSource,
        second: _currentSelectedSong!.second,
        imageSource: _currentSelectedSong!.imageSource,
        name: _currentSelectedSong!.name,
        translation: _currentSelectedSong!.translation,
      ),
    );

    // Ø¨Ø±ÙˆØ²Ø±Ø³Ø§Ù†ÛŒ Ù…ÛŒÙ†ÛŒ Ù¾Ù„ÛŒØ±
    miniPlayerRepo.saveToMiniPlayer(
      MiniPlayerModel(
        songID: _currentSelectedSong!.id,
        songName: _currentSelectedSong!.name,
        songsSingerName: _currentSelectedSong!.singerName,
        songImagePath: _currentSelectedSong!.imageSource,
        songFilePath: _currentSelectedSong!.fileSource,
        minute: _currentSelectedSong!.minute,
        second: _currentSelectedSong!.second,
        categoryID: 0,
        albumID: _currentSelectedSong!.albumId,
        songList: _currentAlbum,
        translation: _currentSelectedSong!.translation,
      ),
    );

    // ØªØ¨Ø¯ÛŒÙ„ Ø¢Ù„Ø¨ÙˆÙ… Ø¨Ù‡ MediaItem queue
    final List<MediaItem> mediaQueue = _currentAlbum!.map((song) {
      return MediaItem(
        id: song.id.toString(),
        album: song.albumId.toString(),
        title: song.name!,
        artist: song.singerName,
        artUri: Uri.parse(song.imageSource!),
        duration: Duration(
          minutes: int.parse(song.minute!),
          seconds: int.parse(song.second!),
        ),
        extras: {"url": song.fileSource},
      );
    }).toList();

    // Ø¨Ø±Ø±Ø³ÛŒ index Ø¢Ù‡Ù†Ú¯ Ø¬Ø§Ø±ÛŒ
    final nowIndex =
        _currentAlbum!.indexWhere((s) => s.id == _currentSelectedSong!.id);

    // Ø§Ú¯Ø± queue Ø®Ø§Ù„ÛŒ Ø§Ø³Øª ÛŒØ§ ØªØºÛŒÛŒØ± Ú©Ø±Ø¯Ù‡
    queue = mediaQueue;

    try {
      // ÙÙ‚Ø· ÙˆÙ‚ØªÛŒ Ø¢Ù‡Ù†Ú¯ Ø¬Ø¯ÛŒØ¯ Ø§Ø³Øª load Ú©Ù†ÛŒÙ…
      if (_currentMediaItem == null ||
          _currentMediaItem?.id != _currentSelectedSong!.id.toString()) {
        await audioHandler.setQueue(queue, nowIndex);

        final mediaItemToPlay = queue[nowIndex];
        _currentMediaItem = mediaItemToPlay;
        await audioHandler.loadSong(mediaItemToPlay); // <-- load Ø¢Ù‡Ù†Ú¯ Ø¬Ø¯ÛŒØ¯
      }

      // Ù‡Ù…ÛŒØ´Ù‡ play ÛŒØ§ resume
      await audioHandler.play();

      // queue Ùˆ current index Ø±Ø§ Ø¨Ù‡ audioHandler Ø¨Ø¯Ù‡ÛŒÙ…
      // await audioHandler.setQueue(queue, nowIndex);
    } catch (e) {
      if (kDebugMode) {
        print("ðŸš¨ Error in play: $e");
      }
    }
  }

  SongDataModel _mapAlbumDataMusicModelToSongDataModel(
      AlbumDataMusicModel song) {
    return SongDataModel(
      id: song.id,
      name: song.name,
      imageSource: song.imageSource,
      fileSource: song.fileSource,
      singerName: song.singerName,
      minute: song.minute,
      second: song.second,
      albumId: song.albumId,
    );
  }

  int? _getCurrentSongIndex(
      List<AlbumDataMusicModel> songs, SongDataModel song) {
    for (int i = 0; i < songs.length; i++) {
      if (songs[i].name == song.name) {
        return i;
      }
    }
    return songs.indexWhere((s) => s.id == song.id);
  }

  Future<void> stopAudio() async {
    await audioHandler.stop();
  }

  Future<void> seekTo(Duration position) async {
    await audioHandler.seek(position);
  }

  @override
  Future<void> close() async {
    if (_audioStream != null) {
      await _audioStream!.cancel(); // Use await to ensure it finishes
      _audioStream = null; // Optionally set to null for safety
    }
    await audioHandler.stop(); // Use await for proper disposal
    return super.close();
  }

  int? getCurrentSongIndex(
    List<AlbumDataMusicModel> songs,
    SongDataModel song,
  ) {
    for (int i = 0; i < songs.length; i++) {
      if (song.id == songs[i].id) {
        return i;
      }
    }
    return null;
  }
}


