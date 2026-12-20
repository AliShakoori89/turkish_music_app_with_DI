import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:just_audio/just_audio.dart';
import '../../../Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import '../../../Features/Play_Song_Page/Domain/entities/mini_player_entity.dart';


class MyAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final MiniPlayerRepository miniPlayerRepo;

  final _player = AudioPlayer(
    handleAudioSessionActivation: true, // Helps with media session handling
  );

  final List<MediaItem> _queue = []; // Keep track of the queue (list of songs)
  int _currentIndex = 0; // Track the current song index

  MyAudioHandler({
    required this.miniPlayerRepo,
  }) {



    _player.playerStateStream.listen((state) {

      debugPrint(
        '🎧 PLAYER STATE: playing=${state.playing}, '
            'processing=${state.processingState}',
      );

      playbackState.add(
        PlaybackState(
          controls: [
            MediaControl.play,
            MediaControl.pause,
            MediaControl.stop,
            MediaControl.skipToPrevious,
            MediaControl.skipToNext,
          ],
          systemActions: const {
            MediaAction.seek,
            MediaAction.seekForward,
            MediaAction.seekBackward,
          },
          playing: state.playing,
          processingState: _convertProcessingState(state.processingState),
          repeatMode: playbackState.value.repeatMode,
        ),
      );
    });

    _player.positionStream.listen((position) {
      final currentState = playbackState.value;
      playbackState.add(
        currentState.copyWith(
          updatePosition: position,
          bufferedPosition: _player.bufferedPosition,
        ),
      );
    },);

    _player.playbackEventStream.listen(
          (_) {},
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('🔴 PLAYBACK STREAM ERROR: $error');
        debugPrintStack(stackTrace: stackTrace);
      },
    );
  }

  @override
  Future<dynamic> customAction(String name,
      [Map<String, dynamic>? extras]) async {
    if (name == 'setUrl' && extras?['url'] != null) {
      final String url = extras!['url'];

      try {
        await _player.setUrl(url);
      } catch (e) {
        debugPrint("🚨 Error setting URL in AudioHandler: $e");
      }
    }
  }


  @override
  Future<void> skipToPrevious() async {
    if (_queue.isEmpty) return;

    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _queue.length - 1;
    }

    mediaItem.add(_queue[_currentIndex]);

    await _player.setUrl(_queue[_currentIndex].extras!['url']);

    final List<MiniPlayerSongEntity> albumSongs = _queue.map((mediaItem) {
      return MiniPlayerSongEntity(
        id: int.parse(mediaItem.id),
        name: mediaItem.title,
        singerName: mediaItem.artist,
        imageSource: mediaItem.artUri.toString(),
        minute: mediaItem.duration!.inMinutes.toString(),
        second: (mediaItem.duration!.inSeconds % 60).toString(),
      );
    }).toList();

    final song = MiniPlayerEntity(
      songID: int.parse(_queue[_currentIndex].id),
      songName: _queue[_currentIndex].title,
      songsSingerName: _queue[_currentIndex].artist,
      songImagePath: _queue[_currentIndex].artUri.toString(),
      songFilePath: _queue[_currentIndex].extras!['url'],
      minute: _queue[_currentIndex].duration!.inMinutes.toString(),
      second: _queue[_currentIndex].duration!.inSeconds.toString(),
      categoryID: 0,
      albumID: _queue[_currentIndex].extras!['albumID'],
      songList: albumSongs,
      translation: _queue[_currentIndex].extras!['translation'],
    );

    miniPlayerRepo.saveToMiniPlayer(song);

    await play();
  }


  @override
  Future<void> skipToNext() async {
    if (_queue.isEmpty) return;

    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
    } else {
      _currentIndex = 0;
    }

    mediaItem.add(_queue[_currentIndex]);

    await _player.setUrl(_queue[_currentIndex].extras!['url']);

    final List<MiniPlayerSongEntity> albumSongs = _queue.map((mediaItem) {
      return MiniPlayerSongEntity(
        id: int.parse(mediaItem.id),
        name: mediaItem.title,
        singerName: mediaItem.artist,
        imageSource: mediaItem.artUri.toString(),
        minute: mediaItem.duration!.inMinutes.toString(),
        second: (mediaItem.duration!.inSeconds % 60).toString(),
        album: mediaItem.album,
        albumId: mediaItem.extras!['albumID'],
        fileSource: mediaItem.extras!['url'],
        categories: null,
        translation: mediaItem.extras!['translation'],
      );
    }).toList();

    final song = MiniPlayerEntity(
      songID: int.parse(_queue[_currentIndex].id),
      songName: _queue[_currentIndex].title,
      songsSingerName: _queue[_currentIndex].artist,
      songImagePath: _queue[_currentIndex].artUri.toString(),
      songFilePath: _queue[_currentIndex].extras!['url'],
      minute: _queue[_currentIndex].duration!.inMinutes.toString(),
      second: _queue[_currentIndex].duration!.inSeconds.toString(),
      categoryID: 0,
      albumID: _queue[_currentIndex].extras!['albumID'],
      songList: albumSongs,
      translation: _queue[_currentIndex].extras!['translation'],
    );

    miniPlayerRepo.saveToMiniPlayer(song);

    await play();
  }

  @override
  Future<void> play() async {
    debugPrint('🔊 MyAudioHandler.play() CALLED');

    if (!_player.playing) {
      unawaited(
        _player.play().catchError(
              (Object error, StackTrace stackTrace) {
            debugPrint('🔴 PLAYER PLAY ERROR: $error');
            debugPrintStack(stackTrace: stackTrace);
          },
        ),
      );
    }
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }


  Future<void> setQueue(List<MediaItem> songs, int currentIndex) async {
    if (songs.isEmpty) {
      _queue.clear();
      _currentIndex = 0;

      mediaItem.add(null);
      updateQueue([]);

      return;
    }

    if (currentIndex < 0 || currentIndex >= songs.length) {
      throw RangeError.index(currentIndex, songs, 'currentIndex');
    }

    _queue
      ..clear()
      ..addAll(songs);

    _currentIndex = currentIndex;

    updateQueue(List<MediaItem>.unmodifiable(_queue));
    mediaItem.add(_queue[_currentIndex]);
  }


  AudioProcessingState _convertProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
      case ProcessingState.buffering:
        return AudioProcessingState.loading;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }


  Future<void> loadSong(MediaItem item) async {
    final rawUrl = item.extras?['url'];

    if (rawUrl is! String || rawUrl.trim().isEmpty) {
      throw ArgumentError('آدرس آهنگ معتبر نیست.');
    }

    final uri = Uri.tryParse(rawUrl.trim());

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError('فرمت آدرس آهنگ معتبر نیست.');
    }

    await _player.setUrl(uri.toString());
    mediaItem.add(item);
  }
}
