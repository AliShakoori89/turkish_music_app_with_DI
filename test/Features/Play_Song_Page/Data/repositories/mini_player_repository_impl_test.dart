
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Play_Song_Page/Data/dataSources/mini_player_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/models/mini_player_model.dart';
import 'package:ritim/Features/Play_Song_Page/Data/repositories/mini_player_repository_impl.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/entities/mini_player_entity.dart';

class FakeMiniPlayerLocalDataSource
    implements MiniPlayerLocalDataSource {
  MiniPlayerModel? savedSong;
  MiniPlayerModel? songToLoad;

  int saveCalls = 0;
  int loadCalls = 0;

  @override
  Future<void> saveSong(MiniPlayerModel song) async {
    savedSong = song;
    saveCalls++;
  }

  @override
  Future<MiniPlayerModel?> loadSong() async {
    loadCalls++;
    return songToLoad;
  }
}

void main() {
  late FakeMiniPlayerLocalDataSource dataSource;
  late MiniPlayerRepositoryImpl repository;

  const entity = MiniPlayerEntity(
    songID: 1,
    songName: 'Test Song',
    songsSingerName: 'Test Singer',
    songImagePath: 'image.jpg',
    songFilePath: 'song.mp3',
    minute: '3',
    second: '30',
    categoryID: 2,
    albumID: 3,
    songList: null,
    translation: 'Translation',
  );

  final model = MiniPlayerModel(
    songID: 1,
    songName: 'Test Song',
    songsSingerName: 'Test Singer',
    songImagePath: 'image.jpg',
    songFilePath: 'song.mp3',
    minute: '3',
    second: '30',
    categoryID: 2,
    albumID: 3,
    songList: null,
    translation: 'Translation',
  );

  setUp(() {
    dataSource = FakeMiniPlayerLocalDataSource();
    repository = MiniPlayerRepositoryImpl(dataSource);
  });

  group('MiniPlayerRepositoryImpl', () {
    test('should save song and update current song', () async {
      await repository.saveToMiniPlayer(entity);

      expect(repository.song, entity);
      expect(dataSource.savedSong, isNotNull);
      expect(dataSource.savedSong!.songID, entity.songID);
      expect(dataSource.savedSong!.songName, entity.songName);
      expect(dataSource.saveCalls, 1);
    });

    test('should emit true after saving song', () async {
      final streamFuture = repository.getMiniPlayerStream().first;

      await repository.saveToMiniPlayer(entity);

      expect(await streamFuture, isTrue);
    });

    test('should load last saved song', () async {
      dataSource.songToLoad = model;

      await repository.loadLastSong();

      expect(repository.song, isNotNull);
      expect(repository.song!.songID, entity.songID);
      expect(repository.song!.songName, entity.songName);
      expect(repository.song!.songsSingerName, entity.songsSingerName);
      expect(dataSource.loadCalls, 1);
    });

    test('should emit true after loading last song', () async {
      dataSource.songToLoad = model;

      final streamFuture = repository.getMiniPlayerStream().first;

      await repository.loadLastSong();

      expect(await streamFuture, isTrue);
    });

    test('should not update song when no saved song exists', () async {
      dataSource.songToLoad = null;

      await repository.loadLastSong();

      expect(repository.song, isNull);
      expect(dataSource.loadCalls, 1);
    });
  });
}
