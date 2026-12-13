import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Features/Play_Song_Page/Data/dataSources/current_song_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CurrentSongLocalDataSource dataSource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dataSource = CurrentSongLocalDataSource();
  });

  group('CurrentSongLocalDataSource', () {
    test('should save songID and albumID to SharedPreferences', () async {
      await dataSource.saveCurrentSong(
        songId: 12,
        albumId: 5,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getInt('songID'), 12);
      expect(prefs.getInt('albumID'), 5);
    });

    test('should overwrite previously saved songID and albumID', () async {
      SharedPreferences.setMockInitialValues({
        'songID': 1,
        'albumID': 2,
      });

      await dataSource.saveCurrentSong(
        songId: 20,
        albumId: 8,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getInt('songID'), 20);
      expect(prefs.getInt('albumID'), 8);
    });
  });
}