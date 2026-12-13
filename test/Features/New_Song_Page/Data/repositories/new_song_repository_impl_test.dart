import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/New_Song_Page/Data/dataSources/new_song_remote_data_source.dart';
import 'package:ritim/Features/New_Song_Page/Data/models/new_song_model.dart';
import 'package:ritim/Features/New_Song_Page/Data/repositories/new_song_repository_impl.dart';

class FakeNewSongRemoteDataSource implements NewSongRemoteDataSource {
  FakeNewSongRemoteDataSource({
    List<NewSongDataModel>? songs,
    this.error,
  }) : songs = songs ?? [];

  final List<NewSongDataModel> songs;
  final Object? error;

  int callCount = 0;

  @override
  Future<List<NewSongDataModel>> getNewSongs() async {
    callCount++;

    if (error != null) {
      throw error!;
    }

    return songs;
  }
}

NewSongDataModel createSong(int id) {
  return NewSongDataModel(
    id: id,
    name: 'Song $id',
    isNew: true,
    playCount: id * 100,
    imageSource: 'song_$id.jpg',
    fileSource: 'song_$id.mp3',
    minute: '3',
    second: '45',
    singerName: 'Singer $id',
    categories: [
      NewSongCategoriesModel(
        id: id + 100,
        title: 'Category $id',
        imageSource: 'category_$id.jpg',
        creationDate: '2026-01-01',
      ),
    ],
    albumId: id + 200,
    album: NewSongAlbumModel(
      id: id + 200,
      name: 'Album $id',
      imageSource: 'album_$id.jpg',
      singerId: id + 300,
      isNew: true,
      singer: NewSongSingerModel(
        id: id + 300,
        name: 'Singer $id',
        imageSource: 'singer_$id.jpg',
        isBest: true,
      ),
    ),
    creationDate: '2026-02-01',
    translation: 'Translation $id',
  );
}

void main() {
  group('NewSongRepositoryImpl', () {
    test('maps song model and nested models to entities', () async {
      final dataSource = FakeNewSongRemoteDataSource(
        songs: [createSong(1)],
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getNewMusic();

      expect(result, hasLength(1));

      final song = result.first;

      expect(song.id, 1);
      expect(song.name, 'Song 1');
      expect(song.isNew, true);
      expect(song.playCount, 100);
      expect(song.imageSource, 'song_1.jpg');
      expect(song.fileSource, 'song_1.mp3');
      expect(song.minute, '3');
      expect(song.second, '45');
      expect(song.singerName, 'Singer 1');
      expect(song.albumId, 201);
      expect(song.creationDate, '2026-02-01');
      expect(song.translation, 'Translation 1');

      expect(song.categories, hasLength(1));
      expect(song.categories!.first.id, 101);
      expect(song.categories!.first.title, 'Category 1');
      expect(song.categories!.first.imageSource, 'category_1.jpg');

      expect(song.album, isNotNull);
      expect(song.album!.id, 201);
      expect(song.album!.name, 'Album 1');
      expect(song.album!.imageSource, 'album_1.jpg');
      expect(song.album!.singerId, 301);
      expect(song.album!.isNew, true);

      expect(song.album!.singer, isNotNull);
      expect(song.album!.singer!.id, 301);
      expect(song.album!.singer!.name, 'Singer 1');
      expect(song.album!.singer!.imageSource, 'singer_1.jpg');
      expect(song.album!.singer!.isBest, true);

      expect(dataSource.callCount, 1);
    });

    test('getNewMusic returns last four songs in original order', () async {
      final dataSource = FakeNewSongRemoteDataSource(
        songs: List.generate(6, (index) => createSong(index + 1)),
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getNewMusic();

      expect(result, hasLength(4));
      expect(
        result.map((song) => song.id).toList(),
        [3, 4, 5, 6],
      );
    });

    test('getNewMusic returns all songs when fewer than four exist', () async {
      final dataSource = FakeNewSongRemoteDataSource(
        songs: [
          createSong(1),
          createSong(2),
          createSong(3),
        ],
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getNewMusic();

      expect(result, hasLength(3));
      expect(
        result.map((song) => song.id).toList(),
        [1, 2, 3],
      );
    });

    test('getNewMusic returns empty list when source is empty', () async {
      final dataSource = FakeNewSongRemoteDataSource();

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getNewMusic();

      expect(result, isEmpty);
    });

    test('getAllNewMusic reverses the songs order', () async {
      final dataSource = FakeNewSongRemoteDataSource(
        songs: List.generate(5, (index) => createSong(index + 1)),
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getAllNewMusic();

      expect(result, hasLength(5));
      expect(
        result.map((song) => song.id).toList(),
        [5, 4, 3, 2, 1],
      );
    });

    test('getAllNewMusic returns maximum 60 songs', () async {
      final dataSource = FakeNewSongRemoteDataSource(
        songs: List.generate(65, (index) => createSong(index + 1)),
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getAllNewMusic();

      expect(result, hasLength(60));
      expect(result.first.id, 65);
      expect(result.last.id, 6);
    });

    test('getAllNewMusic returns empty list when source is empty', () async {
      final dataSource = FakeNewSongRemoteDataSource();

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getAllNewMusic();

      expect(result, isEmpty);
    });

    test('getNewMusic returns empty list when source throws error', () async {
      final dataSource = FakeNewSongRemoteDataSource(
        error: Exception('Network error'),
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getNewMusic();

      expect(result, isEmpty);
    });

    test('getAllNewMusic returns empty list when source throws error',
        () async {
      final dataSource = FakeNewSongRemoteDataSource(
        error: Exception('Network error'),
      );

      final repository = NewSongRepositoryImpl(dataSource);

      final result = await repository.getAllNewMusic();

      expect(result, isEmpty);
    });
  });
}
