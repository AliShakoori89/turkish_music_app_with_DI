import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';
import 'package:ritim/Features/Playlist_Page/Domain/repositories/play_list_repository.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/add_music_id_to_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/add_to_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/get_music_from_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/is_music_in_playlist.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/remove_from_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/remove_music_id_from_list.dart';

class FakePlayListRepository implements PlayListRepository {
  bool addResult = true;
  bool removeResult = true;
  bool isFavoriteResult = false;

  int? addedMusicId;
  int? removedMusicId;
  int? savedMusicId;
  int? deletedMusicId;
  int? checkedMusicId;

  int getMusicCallCount = 0;

  List<PlaylistSongEntity> musicList = [];

  @override
  Future<bool> addToPlayList(int musicID) async {
    addedMusicId = musicID;
    return addResult;
  }

  @override
  Future<bool> removeFromPlayList(int musicID) async {
    removedMusicId = musicID;
    return removeResult;
  }

  @override
  Future<List<PlaylistSongEntity>> getMusicFromPlayList() async {
    getMusicCallCount++;
    return musicList;
  }

  @override
  Future<void> addMusicIDToList(int id) async {
    savedMusicId = id;
  }

  @override
  Future<void> removeMusicIDFromList(int id) async {
    deletedMusicId = id;
  }

  @override
  Future<bool> isMusicInPlaylist(int id) async {
    checkedMusicId = id;
    return isFavoriteResult;
  }
}

void main() {
  late FakePlayListRepository repository;

  setUp(() {
    repository = FakePlayListRepository();
  });

  group('AddToPlayList', () {
    test('should forward music ID and return repository result', () async {
      final useCase = AddToPlayList(repository);

      final result = await useCase(15);

      expect(repository.addedMusicId, 15);
      expect(result, isTrue);
    });

    test('should return false when repository fails', () async {
      repository.addResult = false;

      final useCase = AddToPlayList(repository);

      final result = await useCase(15);

      expect(result, isFalse);
      expect(repository.addedMusicId, 15);
    });
  });

  group('RemoveFromPlayList', () {
    test('should forward music ID and return repository result', () async {
      final useCase = RemoveFromPlayList(repository);

      final result = await useCase(20);

      expect(repository.removedMusicId, 20);
      expect(result, isTrue);
    });

    test('should return false when repository fails', () async {
      repository.removeResult = false;

      final useCase = RemoveFromPlayList(repository);

      final result = await useCase(20);

      expect(result, isFalse);
    });
  });

  group('GetMusicFromPlayList', () {
    test('should return repository music list', () async {
      repository.musicList = [
        PlaylistSongEntity(id: 1, name: 'Song One'),
        PlaylistSongEntity(id: 2, name: 'Song Two'),
      ];

      final useCase = GetMusicFromPlayList(repository);

      final result = await useCase();

      expect(repository.getMusicCallCount, 1);
      expect(result, hasLength(2));
      expect(result.first.name, 'Song One');
      expect(result.last.name, 'Song Two');
    });

    test('should return empty list when repository list is empty', () async {
      final useCase = GetMusicFromPlayList(repository);

      final result = await useCase();

      expect(result, isEmpty);
      expect(repository.getMusicCallCount, 1);
    });
  });

  group('AddMusicIDToList', () {
    test('should forward music ID to repository', () async {
      final useCase = AddMusicIDToList(repository);

      await useCase(30);

      expect(repository.savedMusicId, 30);
    });
  });

  group('RemoveMusicIDFromList', () {
    test('should forward music ID to repository', () async {
      final useCase = RemoveMusicIDFromList(repository);

      await useCase(40);

      expect(repository.deletedMusicId, 40);
    });
  });

  group('IsMusicInPlaylist', () {
    test('should return true when music is favorite', () async {
      repository.isFavoriteResult = true;

      final useCase = IsMusicInPlaylist(repository);

      final result = await useCase(50);

      expect(repository.checkedMusicId, 50);
      expect(result, isTrue);
    });

    test('should return false when music is not favorite', () async {
      repository.isFavoriteResult = false;

      final useCase = IsMusicInPlaylist(repository);

      final result = await useCase(50);

      expect(repository.checkedMusicId, 50);
      expect(result, isFalse);
    });
  });
}

