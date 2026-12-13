import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/get_recently_played_songs.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';

class FakeRecentlyPlaySongRepository
    implements RecentlyPlaySongRepository {
  List<RecentlyPlayedSongEntity> songs = [];

  RecentlyPlayedSongEntity? savedSong;

  int getCallCount = 0;
  int saveCallCount = 0;

  @override
  Stream<void> get updateStream => const Stream<void>.empty();

  @override
  Future<List<RecentlyPlayedSongEntity>> getAllSongsRepo() async {
    getCallCount++;
    return songs;
  }

  @override
  Future<void> saveRecentlyPlayedSong(
    RecentlyPlayedSongEntity song,
  ) async {
    saveCallCount++;
    savedSong = song;
  }
}

void main() {
  late FakeRecentlyPlaySongRepository repository;

  setUp(() {
    repository = FakeRecentlyPlaySongRepository();
  });

  group('GetRecentlyPlayedSongs', () {
    test('should return songs from repository', () async {
      repository.songs = const [
        RecentlyPlayedSongEntity(
          id: 1,
          name: 'Song One',
          singerName: 'Singer One',
          fileSource: '/audio/one.mp3',
        ),
        RecentlyPlayedSongEntity(
          id: 2,
          name: 'Song Two',
          singerName: 'Singer Two',
          fileSource: '/audio/two.mp3',
        ),
      ];

      final useCase = GetRecentlyPlayedSongs(repository);

      final result = await useCase();

      expect(result, repository.songs);
      expect(result, hasLength(2));
      expect(repository.getCallCount, 1);
    });

    test('should return an empty list when repository has no songs',
        () async {
      final useCase = GetRecentlyPlayedSongs(repository);

      final result = await useCase();

      expect(result, isEmpty);
      expect(repository.getCallCount, 1);
    });
  });

  group('SaveRecentlyPlayedSong', () {
    test('should forward song to repository', () async {
      const song = RecentlyPlayedSongEntity(
        id: 10,
        name: 'Test Song',
        singerName: 'Test Singer',
        fileSource: '/audio/test.mp3',
        imageSource: '/images/test.jpg',
      );

      final useCase = SaveRecentlyPlayedSong(repository);

      await useCase(song);

      expect(repository.saveCallCount, 1);
      expect(repository.savedSong, song);
    });
  });
}
