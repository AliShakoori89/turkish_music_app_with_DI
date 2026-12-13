import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Features/Play_Song_Page/Data/dataSources/current_song_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/repositories/current_song_repository_impl.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/entities/current_song_entity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CurrentSongRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});

    repository = CurrentSongRepositoryImpl(
      CurrentSongLocalDataSource(),
    );
  });

  group('CurrentSongRepositoryImpl', () {
    test('should save current song entity through local data source', () async {
      const currentSong = CurrentSongEntity(
        songId: 15,
        albumId: 7,
      );

      await repository.saveCurrentSong(currentSong);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getInt('songID'), 15);
      expect(prefs.getInt('albumID'), 7);
    });
  });
}