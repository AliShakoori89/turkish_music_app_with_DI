import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Core/Utils/helpers/audio_handler.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/current_song_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/entities/current_song_entity.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/save_current_song.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';
import 'package:ritim/Features/Play_Song_Page/Data/song_model.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/entities/mini_player_entity.dart';
import 'package:ritim/Features/Play_Song_Page/Data/dataSources/mini_player_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/repositories/mini_player_repository_impl.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/save_mini_player.dart';

class FakeAudioHandler extends BaseAudioHandler implements MyAudioHandler {

  @override
  final MiniPlayerRepository miniPlayerRepo;

  int playCalls = 0;
  int pauseCalls = 0;
  int stopCalls = 0;
  int setQueueCalls = 0;
  int loadSongCalls = 0;

  final List<Duration> seekCalls = [];
  final List<AudioServiceRepeatMode> repeatModes = [];
  final List<MediaItem> loadedSongs = [];
  List<MediaItem> lastQueue = [];

  FakeAudioHandler(this.miniPlayerRepo);

  @override
  Future<void> play() async {
    playCalls++;
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> seek(Duration position) async {
    seekCalls.add(position);
  }

  @override
  Future<void> setQueue(List<MediaItem> songs, int currentIndex) async {
    setQueueCalls++;
    lastQueue = List<MediaItem>.from(songs);
  }

  @override
  Future<void> loadSong(MediaItem item) async {
    loadSongCalls++;
    loadedSongs.add(item);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    repeatModes.add(repeatMode);
    playbackState.add(
      playbackState.value.copyWith(repeatMode: repeatMode),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

class FakeRecentlyPlayedSongRepository
    implements RecentlyPlaySongRepository {
  final List<RecentlyPlayedSongEntity> savedSongs = [];

  @override
  Stream<void> get updateStream => const Stream<void>.empty();

  @override
  Future<List<RecentlyPlayedSongEntity>> getAllSongsRepo() async => [];

  @override
  Future<void> saveRecentlyPlayedSong(RecentlyPlayedSongEntity song) async {
    savedSongs.add(song);
  }
}

class FakeCurrentSongRepository implements CurrentSongRepository {
  final List<CurrentSongEntity> savedSongs = [];

  @override
  Future<void> saveCurrentSong(CurrentSongEntity currentSong) async {
    savedSongs.add(currentSong);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioHandler audioHandler;
  late FakeRecentlyPlayedSongRepository recentlyPlayedRepository;
  late FakeCurrentSongRepository currentSongRepository;
  late AudioControlBloc bloc;
  late MiniPlayerRepository miniPlayerRepository;

  final song = SongDataModel(
    id: 1,
    name: 'Test Song',
    imageSource: 'https://example.com/image.jpg',
    fileSource: 'https://example.com/song.mp3',
    minute: '3',
    second: '20',
    singerName: 'Test Singer',
    albumId: 10,
    translation: '',
  );

  final albumTrack = MiniPlayerSongEntity(
    id: 1,
    name: 'Test Song',
    imageSource: 'https://example.com/image.jpg',
    fileSource: 'https://example.com/song.mp3',
    minute: '3',
    second: '20',
    singerName: 'Test Singer',
    albumId: 10,
    translation: '',
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    miniPlayerRepository = MiniPlayerRepositoryImpl(
      MiniPlayerLocalDataSource(),
    );

    audioHandler = FakeAudioHandler(miniPlayerRepository);

    recentlyPlayedRepository = FakeRecentlyPlayedSongRepository();
    currentSongRepository = FakeCurrentSongRepository();

    bloc = AudioControlBloc(
      audioHandler: audioHandler,
      saveRecentlyPlayedSong:
          SaveRecentlyPlayedSong(recentlyPlayedRepository),
      saveMiniPlayer: SaveMiniPlayer(miniPlayerRepository),
      saveCurrentSong: SaveCurrentSong(currentSongRepository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('repeat one replays the same song when playback completes', () async {
    final expectation = expectLater(
      bloc.stream,
      emits(isA<AudioPlayedState>()),
    );

    bloc.add(
      PlaySongEvent(
        currentSong: song,
        currentAlbum: [albumTrack],
      ),
    );

    await expectation;

    bloc.add(RepeatSongEvent());
    await Future<void>.delayed(Duration.zero);

    audioHandler.playbackState.add(
      audioHandler.playbackState.value.copyWith(
        processingState: AudioProcessingState.completed,
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(audioHandler.seekCalls, [Duration.zero]);
    expect(audioHandler.playCalls, 2);

    expect(bloc.currentSelectedSong?.id, song.id);
    expect(recentlyPlayedRepository.savedSongs, hasLength(1));
    expect(audioHandler.loadSongCalls, 1);
  });

  test('initial state is AudioControlInitial', () {
    expect(bloc.state, isA<AudioControlInitial>());
  });

  test('plays song and saves it to recently played', () async {
    final expectation = expectLater(
      bloc.stream,
      emits(
        isA<AudioPlayedState>().having(
          (state) => state.songModel.id,
          'song id',
          song.id,
        ),
      ),
    );

    bloc.add(
      PlaySongEvent(
        currentSong: song,
        currentAlbum: [albumTrack],
      ),
    );

    await expectation;

    expect(bloc.currentSelectedSong?.id, song.id);
    expect(recentlyPlayedRepository.savedSongs, hasLength(1));
    expect(recentlyPlayedRepository.savedSongs.single.id, song.id);
    expect(recentlyPlayedRepository.savedSongs.single.name, song.name);

    expect(audioHandler.setQueueCalls, 1);
    expect(audioHandler.loadSongCalls, 1);
    expect(audioHandler.playCalls, 1);

    expect(bloc.queue, hasLength(1));
    expect(bloc.queue.single.id, song.id.toString());
  });

  test('pause event calls audio handler pause', () async {
    bloc.add(PauseSongEvent());

    await Future<void>.delayed(Duration.zero);

    expect(audioHandler.pauseCalls, 1);
  });

  test('resume event calls audio handler play', () async {
    bloc.add(ResumeSongEvent());

    await Future<void>.delayed(Duration.zero);

    expect(audioHandler.playCalls, 1);
  });

  test('repeat event enables repeat-one mode', () async {
    bloc.add(RepeatSongEvent());

    await Future<void>.delayed(Duration.zero);

    expect(
      audioHandler.repeatModes,
      [AudioServiceRepeatMode.one],
    );
  });

  test('stop repeating event disables repeat mode', () async {
    bloc.add(StopRepeatingEvent());

    await Future<void>.delayed(Duration.zero);

    expect(
      audioHandler.repeatModes,
      [AudioServiceRepeatMode.none],
    );
  });

  test('initial song event emits initial state', () async {
    final expectation = expectLater(
      bloc.stream,
      emits(isA<AudioControlInitial>()),
    );

    bloc.add(InitialSongEvent());

    await expectation;
  });
  test('song completed plays next song and saves current song', () async {
    final secondSong = SongDataModel(
      id: 2,
      name: 'Second Song',
      imageSource: 'https://example.com/image2.jpg',
      fileSource: 'https://example.com/song2.mp3',
      minute: '4',
      second: '10',
      singerName: 'Test Singer',
      albumId: 10,
      translation: '',
    );

    final secondAlbumTrack = MiniPlayerSongEntity(
      id: 2,
      name: 'Second Song',
      imageSource: 'https://example.com/image2.jpg',
      fileSource: 'https://example.com/song2.mp3',
      minute: '4',
      second: '10',
      singerName: 'Test Singer',
      albumId: 10,
      translation: '',
    );

    final album = [albumTrack, secondAlbumTrack];

    final firstPlayExpectation = expectLater(
      bloc.stream,
      emits(isA<AudioPlayedState>()),
    );

    bloc.add(
      PlaySongEvent(
        currentSong: song,
        currentAlbum: album,
      ),
    );

    await firstPlayExpectation;

    final nextSongExpectation = expectLater(
      bloc.stream,
      emits(
        isA<AudioPlayedState>().having(
          (state) => state.songModel.id,
          'next song id',
          secondSong.id,
        ),
      ),
    );

    bloc.add(SongCompletedEvent());

    await nextSongExpectation;

    expect(bloc.currentSelectedSong?.id, secondSong.id);
    expect(recentlyPlayedRepository.savedSongs, hasLength(2));
    expect(recentlyPlayedRepository.savedSongs.last.id, secondSong.id);

    expect(currentSongRepository.savedSongs, hasLength(1));
    expect(currentSongRepository.savedSongs.single.songId, secondSong.id);
    expect(currentSongRepository.savedSongs.single.albumId, 10);
  });
  test('song completed wraps to first song after last song', () async {
    final secondSong = SongDataModel(
      id: 2,
      name: 'Second Song',
      imageSource: 'https://example.com/image2.jpg',
      fileSource: 'https://example.com/song2.mp3',
      minute: '4',
      second: '10',
      singerName: 'Test Singer',
      albumId: 10,
      translation: '',
    );

    final secondAlbumTrack = MiniPlayerSongEntity(
      id: 2,
      name: 'Second Song',
      imageSource: 'https://example.com/image2.jpg',
      fileSource: 'https://example.com/song2.mp3',
      minute: '4',
      second: '10',
      singerName: 'Test Singer',
      albumId: 10,
      translation: '',
    );

    final album = [albumTrack, secondAlbumTrack];

    final firstPlay = expectLater(
      bloc.stream,
      emits(isA<AudioPlayedState>()),
    );

    bloc.add(
      PlaySongEvent(
        currentSong: secondSong,
        currentAlbum: album,
      ),
    );

    await firstPlay;

    final wrappedPlay = expectLater(
      bloc.stream,
      emits(
        isA<AudioPlayedState>().having(
          (state) => state.songModel.id,
          'wrapped song id',
          song.id,
        ),
      ),
    );

    bloc.add(SongCompletedEvent());

    await wrappedPlay;

    expect(bloc.currentSelectedSong?.id, song.id);
    expect(recentlyPlayedRepository.savedSongs, hasLength(2));
    expect(recentlyPlayedRepository.savedSongs.last.id, song.id);

    expect(currentSongRepository.savedSongs, hasLength(1));
    expect(currentSongRepository.savedSongs.single.songId, song.id);
  });
  test('previous song moves backward and wraps to last song', () async {
    final secondSong = SongDataModel(
      id: 2,
      name: 'Second Song',
      imageSource: 'https://example.com/image2.jpg',
      fileSource: 'https://example.com/song2.mp3',
      minute: '4',
      second: '10',
      singerName: 'Test Singer',
      albumId: 10,
      translation: '',
    );

    final secondAlbumTrack = MiniPlayerSongEntity(
      id: 2,
      name: 'Second Song',
      imageSource: 'https://example.com/image2.jpg',
      fileSource: 'https://example.com/song2.mp3',
      minute: '4',
      second: '10',
      singerName: 'Test Singer',
      albumId: 10,
      translation: '',
    );

    final album = [albumTrack, secondAlbumTrack];

    final firstPlay = expectLater(
      bloc.stream,
      emits(isA<AudioPlayedState>()),
    );

    bloc.add(
      PlaySongEvent(
        currentSong: secondSong,
        currentAlbum: album,
      ),
    );

    await firstPlay;

    final previousPlay = expectLater(
      bloc.stream,
      emits(
        isA<AudioPlayedState>().having(
          (state) => state.songModel.id,
          'previous song id',
          song.id,
        ),
      ),
    );

    bloc.add(PlayPreviousLocalSongEvent(localSongs: []));

    await previousPlay;

    expect(bloc.currentSelectedSong?.id, song.id);

    final wrappedPlay = expectLater(
      bloc.stream,
      emits(
        isA<AudioPlayedState>().having(
          (state) => state.songModel.id,
          'wrapped previous song id',
          secondSong.id,
        ),
      ),
    );

    bloc.add(PlayPreviousLocalSongEvent(localSongs: []));

    await wrappedPlay;

    expect(bloc.currentSelectedSong?.id, secondSong.id);
    expect(recentlyPlayedRepository.savedSongs, hasLength(3));
    expect(recentlyPlayedRepository.savedSongs.last.id, secondSong.id);

    expect(currentSongRepository.savedSongs, hasLength(2));
    expect(currentSongRepository.savedSongs.last.songId, secondSong.id);
  });
}
