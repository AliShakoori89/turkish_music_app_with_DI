import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/New_Song_Page/Domain/entities/new_song_entity.dart';
import 'package:ritim/Features/New_Song_Page/Domain/repositories/new_song_repository.dart';
import 'package:ritim/Features/New_Song_Page/Domain/useCases/get_new_songs.dart';
import 'package:ritim/Features/New_Song_Page/Domain/useCases/get_all_new_songs.dart';

class FakeNewSongRepository implements NewSongRepository {
  FakeNewSongRepository({
    this.newMusicResult,
    this.allMusicResult,
  });

  final List<NewSongEntity>? newMusicResult;
  final List<NewSongEntity>? allMusicResult;

  int getNewMusicCallCount = 0;
  int getAllNewMusicCallCount = 0;

  @override
  Future<List<NewSongEntity>> getNewMusic() async {
    getNewMusicCallCount++;
    return newMusicResult ?? [];
  }

  @override
  Future<List<NewSongEntity>> getAllNewMusic() async {
    getAllNewMusicCallCount++;
    return allMusicResult ?? [];
  }
}

void main() {
  group('GetNewSongs', () {
    test('calls getNewMusic and returns its result', () async {
      final songs = [
        NewSongEntity(id: 1, name: 'Song 1'),
        NewSongEntity(id: 2, name: 'Song 2'),
      ];

      final repository = FakeNewSongRepository(
        newMusicResult: songs,
      );

      final useCase = GetNewSongs(repository);

      final result = await useCase();

      expect(result, same(songs));
      expect(repository.getNewMusicCallCount, 1);
      expect(repository.getAllNewMusicCallCount, 0);
    });

    test('returns empty list when repository result is empty', () async {
      final repository = FakeNewSongRepository();
      final useCase = GetNewSongs(repository);

      final result = await useCase();

      expect(result, isEmpty);
      expect(repository.getNewMusicCallCount, 1);
    });
  });

  group('GetAllNewSongs', () {
    test('calls getAllNewMusic and returns its result', () async {
      final songs = [
        NewSongEntity(id: 3, name: 'Song 3'),
        NewSongEntity(id: 2, name: 'Song 2'),
        NewSongEntity(id: 1, name: 'Song 1'),
      ];

      final repository = FakeNewSongRepository(
        allMusicResult: songs,
      );

      final useCase = GetAllNewSongs(repository);

      final result = await useCase();

      expect(result, same(songs));
      expect(repository.getAllNewMusicCallCount, 1);
      expect(repository.getNewMusicCallCount, 0);
    });

    test('returns empty list when repository result is empty', () async {
      final repository = FakeNewSongRepository();
      final useCase = GetAllNewSongs(repository);

      final result = await useCase();

      expect(result, isEmpty);
      expect(repository.getAllNewMusicCallCount, 1);
    });
  });
}
