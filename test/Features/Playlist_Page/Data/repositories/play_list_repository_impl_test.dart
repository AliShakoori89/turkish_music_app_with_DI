import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Playlist_Page/Data/dataSources/playlist_remote_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Features/Playlist_Page/Data/repositories/play_list_repository_impl.dart';

void main() {
  late PlayListRepositoryImpl repository;

  PlayListRepositoryImpl createRepository() {
    return PlayListRepositoryImpl(
      dataSource: PlaylistRemoteDataSource(
        dio: Dio(),
      ),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = createRepository();
  });

  group('addMusicIDToList', () {
    test('should save music ID in SharedPreferences', () async {
      await repository.addMusicIDToList(10);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList('playlistIDs'), ['10']);
    });

    test('should preserve previously saved music IDs', () async {
      SharedPreferences.setMockInitialValues({
        'playlistIDs': ['1', '2'],
      });

      repository = createRepository();

      await repository.addMusicIDToList(3);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList('playlistIDs'), ['1', '2', '3']);
    });

    test('should store music IDs as strings', () async {
      await repository.addMusicIDToList(125);

      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList('playlistIDs');

      expect(ids, isNotNull);
      expect(ids!.first, isA<String>());
      expect(ids.first, '125');
    });
  });

  group('removeMusicIDFromList', () {
    test('should remove existing music ID', () async {
      SharedPreferences.setMockInitialValues({
        'playlistIDs': ['1', '2', '3'],
      });

      repository = createRepository();

      await repository.removeMusicIDFromList(2);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList('playlistIDs'), ['1', '3']);
    });

    test('should keep list unchanged when ID does not exist', () async {
      SharedPreferences.setMockInitialValues({
        'playlistIDs': ['1', '2'],
      });

      repository = createRepository();

      await repository.removeMusicIDFromList(5);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList('playlistIDs'), ['1', '2']);
    });

    test('should handle empty playlist', () async {
      await repository.removeMusicIDFromList(10);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList('playlistIDs'), isEmpty);
    });
  });

  group('isMusicInPlaylist', () {
    test('should return true when music ID exists', () async {
      SharedPreferences.setMockInitialValues({
        'playlistIDs': ['10', '20'],
      });

      repository = createRepository();

      expect(await repository.isMusicInPlaylist(10), isTrue);
    });

    test('should return false when music ID does not exist', () async {
      SharedPreferences.setMockInitialValues({
        'playlistIDs': ['10', '20'],
      });

      repository = createRepository();

      expect(await repository.isMusicInPlaylist(30), isFalse);
    });

    test('should return false for empty playlist', () async {
      expect(await repository.isMusicInPlaylist(10), isFalse);
    });
  });

  group('getAccessTokenValue', () {
    test('should return saved access token', () async {
      SharedPreferences.setMockInitialValues({
        'accessToken': 'test-token',
      });

      repository = createRepository();

      expect(await repository.getAccessTokenValue(), 'test-token');
    });

    test('should return null when access token does not exist', () async {
      expect(await repository.getAccessTokenValue(), isNull);
    });
  });
}
