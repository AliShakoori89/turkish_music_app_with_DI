
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Features/Play_Song_Page/Data/dataSources/mini_player_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/models/mini_player_model.dart';

void main() {
  late MiniPlayerLocalDataSource dataSource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dataSource = MiniPlayerLocalDataSource();
  });

  group('MiniPlayerLocalDataSource', () {
    test('should save song to SharedPreferences', () async {
      final song = MiniPlayerModel(
        songID: 1,
        songName: 'Test Song',
        songsSingerName: 'Test Singer',
        songImagePath: 'image.jpg',
        songFilePath: 'song.mp3',
        minute: '3',
        second: '30',
        categoryID: 2,
        albumID: 3,
        songList: [],
        translation: 'Test Translation',
      );

      await dataSource.saveSong(song);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('lastSong'), isNotNull);
    });

    test('should return null when no saved song exists', () async {
      final result = await dataSource.loadSong();

      expect(result, isNull);
    });

    test('should load previously saved song', () async {
      final song = MiniPlayerModel(
        songID: 1,
        songName: 'Test Song',
        songsSingerName: 'Test Singer',
        songImagePath: 'image.jpg',
        songFilePath: 'song.mp3',
        minute: '3',
        second: '30',
        categoryID: 2,
        albumID: 3,
        songList: [],
        translation: 'Test Translation',
      );

      await dataSource.saveSong(song);

      final result = await dataSource.loadSong();

      expect(result, isNotNull);
      expect(result!.songID, song.songID);
      expect(result.songName, song.songName);
      expect(result.songsSingerName, song.songsSingerName);
      expect(result.songFilePath, song.songFilePath);
    });
  });
}
