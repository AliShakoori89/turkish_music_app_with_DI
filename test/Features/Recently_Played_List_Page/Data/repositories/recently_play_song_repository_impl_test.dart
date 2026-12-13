import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Play_Song_Page/Data/save_song_model.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Data/dataSources/recently_played_local_data_source.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Data/repositories/recently_play_song_repository_impl.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';

class FakeRecentlyPlayedLocalDataSource
    implements RecentlyPlayedLocalDataSource {
  List<SaveSongModel> songs = [];

  SaveSongModel? savedSong;

  int saveCallCount = 0;

  @override
  Future<List<SaveSongModel>> getAllRecentlyPlayedSongs() async {
    return songs;
  }

  @override
  Future<void> saveRecentlyPlayedSong(SaveSongModel song) async {
    saveCallCount++;
    savedSong = song;
  }
}

void main() {
  late FakeRecentlyPlayedLocalDataSource dataSource;
  late RecentlyPlaySongRepositoryImpl repository;

  setUp(() {
    dataSource = FakeRecentlyPlayedLocalDataSource();
    repository = RecentlyPlaySongRepositoryImpl(
      dataSource: dataSource,
    );
  });

  tearDown(() async {
    await repository.dispose();
  });

  group('RecentlyPlaySongRepositoryImpl', () {
    test('should return mapped recently played songs', () async {
      dataSource.songs = [
        SaveSongModel(
          id: 1,
          songName: 'Song One',
          singerName: 'Singer One',
          audioFilePath: '/audio/one.mp3',
          imageFilePath: '/images/one.jpg',
          audioFileMin: '03',
          audioFileSec: '30',
          audioFileAlbumId: 5,
          albumName: 'Album One',
          translation: 'Translation One',
        ),
        SaveSongModel(
          id: 2,
          songName: 'Song Two',
          singerName: 'Singer Two',
          audioFilePath: '/audio/two.mp3',
        ),
      ];

      final result = await repository.getAllSongsRepo();

      expect(result, hasLength(2));
      expect(
        result.first,
        const RecentlyPlayedSongEntity(
          id: 1,
          name: 'Song One',
          singerName: 'Singer One',
          fileSource: '/audio/one.mp3',
          imageSource: '/images/one.jpg',
          minute: '03',
          second: '30',
          albumId: 5,
          albumName: 'Album One',
          translation: 'Translation One',
        ),
      );
      expect(result.last.id, 2);
      expect(result.last.name, 'Song Two');
    });

    test('should save a valid recently played song', () async {
      const song = RecentlyPlayedSongEntity(
        id: 10,
        name: 'Test Song',
        singerName: 'Test Singer',
        fileSource: '/audio/test.mp3',
        imageSource: '/images/test.jpg',
      );

      await repository.saveRecentlyPlayedSong(song);

      expect(dataSource.saveCallCount, 1);
      expect(dataSource.savedSong?.id, 10);
      expect(dataSource.savedSong?.songName, 'Test Song');
      expect(dataSource.savedSong?.singerName, 'Test Singer');
      expect(dataSource.savedSong?.audioFilePath, '/audio/test.mp3');
      expect(dataSource.savedSong?.imageFilePath, '/images/test.jpg');
    });

    test('should not save when singer name is null', () async {
      const song = RecentlyPlayedSongEntity(
        name: 'Test Song',
        fileSource: '/audio/test.mp3',
      );

      await repository.saveRecentlyPlayedSong(song);

      expect(dataSource.saveCallCount, 0);
      expect(dataSource.savedSong, isNull);
    });

    test('should not save when file source is null', () async {
      const song = RecentlyPlayedSongEntity(
        name: 'Test Song',
        singerName: 'Test Singer',
      );

      await repository.saveRecentlyPlayedSong(song);

      expect(dataSource.saveCallCount, 0);
      expect(dataSource.savedSong, isNull);
    });

    test('should emit update event after successful save', () async {
      const song = RecentlyPlayedSongEntity(
        name: 'Test Song',
        singerName: 'Test Singer',
        fileSource: '/audio/test.mp3',
      );

      final updateExpectation = expectLater(
        repository.updateStream,
        emits(null),
      );

      await repository.saveRecentlyPlayedSong(song);
      await updateExpectation;
    });

    test('should not emit update event when song is invalid', () async {
      const song = RecentlyPlayedSongEntity(
        name: 'Test Song',
      );

      final updateExpectation = expectLater(
        repository.updateStream,
        emitsDone,
      );

      await repository.saveRecentlyPlayedSong(song);
      await repository.dispose();

      await updateExpectation;
    });
  });
}
