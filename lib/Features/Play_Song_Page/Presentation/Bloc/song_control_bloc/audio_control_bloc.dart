import 'dart:async';
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../Core/Utils/helpers/audio_handler.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';
import 'package:ritim/Features/Play_Song_Page/Data/song_model.dart';
import '../play_button_state_bloc/bloc.dart';
import '../play_button_state_bloc/event.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';
import '../../../Domain/entities/current_song_entity.dart';
import '../../../Domain/useCases/save_current_song.dart';
import '../../../Domain/entities/mini_player_entity.dart';
import '../../../Domain/useCases/save_mini_player.dart';

part 'audio_control_event.dart';
part 'audio_control_state.dart';

enum SongControlStatus { play, pause }

class AudioControlBloc extends Bloc<AudioControlEvent, AudioControlState> {
  List<MediaItem> queue = [];

  List<MiniPlayerSongEntity>? _currentAlbum;
  final SaveCurrentSong saveCurrentSong;
  double currentSongIndex = 0;

  final SaveRecentlyPlayedSong saveRecentlyPlayedSong;
  final SaveMiniPlayer saveMiniPlayer;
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
    required this.saveMiniPlayer,
    required this.saveCurrentSong,
  }) : super(AudioControlInitial()) {

    _audioStream = audioHandler.playbackState.listen((playbackState) async {
      if (playbackState.processingState != AudioProcessingState.completed) {
        return;
      }

      if (_isHandlingCompletion) return;

      _isHandlingCompletion = true;

      try {
        if (playbackState.repeatMode == AudioServiceRepeatMode.one) {
          // ØªÚ©Ø±Ø§Ø± Ù‡Ù…Ø§Ù† Ø¢Ù‡Ù†Ú¯ Ø§Ø² Ø§Ø¨ØªØ¯Ø§
          await audioHandler.seek(Duration.zero);
          unawaited(audioHandler.play());
        } else {
          // Ù¾Ø®Ø´ Ø¢Ù‡Ù†Ú¯ Ø¨Ø¹Ø¯ÛŒ
          add(SongCompletedEvent());
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Error handling song completion: $e');
        }
      } finally {
        _isHandlingCompletion = false;
      }
    });


    on<PlaySongEvent>((event, emit) async {
      _currentSelectedSong = event.currentSong;
      _currentAlbum = event.currentAlbum;

      emit(AudioControlLoadingState());

      try {
        await _playCurrentSong(emit);
        emit(AudioPlayedState(songModel: _currentSelectedSong!));
      } catch (e, stackTrace) {
        if (kDebugMode) {
          debugPrint('PlaySongEvent error: $e');
          debugPrintStack(stackTrace: stackTrace);
        }

        emit(AudioControlErrorState(e.toString()));
      }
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
          .setRepeatMode(AudioServiceRepeatMode.one); // Ã˜Â­Ã˜Â§Ã™â€žÃ˜Âª Ã˜ÂªÃšÂ©Ã˜Â±Ã˜Â§Ã˜Â± Ã›Å’ÃšÂ© Ã˜Â¢Ã™â€¡Ã™â€ ÃšÂ¯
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
        _currentSelectedSong = _mapMiniPlayerSongEntityToSongDataModel(nextSong);
      } else {
        currentIndex = 0;
        final nextSong = _currentAlbum![currentIndex];
        _currentSelectedSong = _mapMiniPlayerSongEntityToSongDataModel(nextSong);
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
        _currentSelectedSong = _mapMiniPlayerSongEntityToSongDataModel(nextSong);
      } else {
        currentIndex = _currentAlbum!.length - 1;
        final nextSong = _currentAlbum![currentIndex];
        _currentSelectedSong = _mapMiniPlayerSongEntityToSongDataModel(nextSong);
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
    final selectedSong = _currentSelectedSong;
    final album = _currentAlbum;

    if (selectedSong == null) return;

    if (album == null || album.isEmpty) {
      throw StateError('Ù„ÛŒØ³Øª Ø¢Ù‡Ù†Ú¯â€ŒÙ‡Ø§ Ø®Ø§Ù„ÛŒ Ø§Ø³Øª.');
    }

    if (selectedSong.id == null) {
      throw StateError('Ø´Ù†Ø§Ø³Ù‡ Ø¢Ù‡Ù†Ú¯ Ø§Ù†ØªØ®Ø§Ø¨â€ŒØ´Ø¯Ù‡ Ù…Ø¹ØªØ¨Ø± Ù†ÛŒØ³Øª.');
    }

    final nowIndex = album.indexWhere(
          (song) => song.id == selectedSong.id,
    );

    if (nowIndex < 0) {
      throw StateError('Ø¢Ù‡Ù†Ú¯ Ø§Ù†ØªØ®Ø§Ø¨â€ŒØ´Ø¯Ù‡ Ø¯Ø± ØµÙ ÙˆØ¬ÙˆØ¯ Ù†Ø¯Ø§Ø±Ø¯.');
    }

    try {
      final mediaQueue = album.map((song) {
        return MediaItem(
          id: song.id.toString(),
          album: song.albumId.toString(),
          title: song.name ?? '',
          artist: song.singerName,
          artUri: Uri.tryParse(song.imageSource ?? ''),
          duration: Duration(
            minutes: int.tryParse(song.minute ?? '') ?? 0,
            seconds: int.tryParse(song.second ?? '') ?? 0,
          ),
          extras: {
            'url': song.fileSource,
          },
        );
      }).toList();

      final mediaItemToPlay = mediaQueue[nowIndex];

      // Ù‡Ù…ÛŒØ´Ù‡ ØµÙ Handler Ø±Ø§ Ø¨Ù‡â€ŒØ±ÙˆØ² Ù…ÛŒâ€ŒÚ©Ù†ÛŒÙ….
      await audioHandler.setQueue(mediaQueue, nowIndex);
      queue = mediaQueue;

      // ÙÙ‚Ø· Ø¯Ø± ØµÙˆØ±Øª ØªØºÛŒÛŒØ± Ø¢Ù‡Ù†Ú¯ ÛŒØ§ Ø¢Ø¯Ø±Ø³ ÙØ§ÛŒÙ„ØŒ Ø¢Ù‡Ù†Ú¯ Ø±Ø§ Ø¨Ø§Ø±Ú¯Ø°Ø§Ø±ÛŒ Ù…ÛŒâ€ŒÚ©Ù†ÛŒÙ….
      final shouldLoadSong =
          _currentMediaItem?.id != mediaItemToPlay.id ||
              _currentMediaItem?.extras?['url'] !=
                  mediaItemToPlay.extras?['url'];

      final songUri = Uri.tryParse(mediaItemToPlay.extras?['url'] ?? '');

      debugPrint('🎵 SELECTED SONG:');
      debugPrint('ID: ${mediaItemToPlay.id}');
      debugPrint('TITLE: ${mediaItemToPlay.title}');
      debugPrint('DURATION: ${mediaItemToPlay.duration}');
      debugPrint('URL HOST: ${songUri?.host}');
      debugPrint('URL PATH: ${songUri?.path}');
      debugPrint('SHOULD LOAD: $shouldLoadSong');

      if (shouldLoadSong) {
        await audioHandler.loadSong(mediaItemToPlay);
        _currentMediaItem = mediaItemToPlay;
      }

      await saveRecentlyPlayedSong(
        RecentlyPlayedSongEntity(
          id: selectedSong.id,
          singerName: selectedSong.singerName,
          albumId: selectedSong.albumId,
          minute: selectedSong.minute,
          fileSource: selectedSong.fileSource,
          second: selectedSong.second,
          imageSource: selectedSong.imageSource,
          name: selectedSong.name,
          translation: selectedSong.translation,
        ),
      );


      await saveMiniPlayer(
        MiniPlayerEntity(
          songID: selectedSong.id,
          songName: selectedSong.name,
          songsSingerName: selectedSong.singerName,
          songImagePath: selectedSong.imageSource,
          songFilePath: selectedSong.fileSource,
          minute: selectedSong.minute,
          second: selectedSong.second,
          categoryID: 0,
          albumID: selectedSong.albumId,
          songList: album,
          translation: selectedSong.translation,
        ),
      );


      await audioHandler.play();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error in _playCurrentSong: $e');
      }
      rethrow;
    }
  }

  SongDataModel _mapMiniPlayerSongEntityToSongDataModel(
      MiniPlayerSongEntity song) {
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
      List<MiniPlayerSongEntity> songs, SongDataModel song) {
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
    List<MiniPlayerSongEntity> songs,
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
