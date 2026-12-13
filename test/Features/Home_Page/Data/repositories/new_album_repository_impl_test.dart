import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Home_Page/Data/new_album_model.dart';
import 'package:ritim/Features/Home_Page/Data/dataSources/new_album_remote_data_source.dart';
import 'package:ritim/Features/Home_Page/Data/repositories/new_album_repository_impl.dart';
import 'package:ritim/Features/Home_Page/Domain/entities/new_album_entity.dart';

class FakeNewAlbumRemoteDataSource implements NewAlbumRemoteDataSource {
  FakeNewAlbumRemoteDataSource({
    this.albums = const [],
    this.error,
  });

  final List<NewAlbumDataModel> albums;
  final Object? error;

  int callCount = 0;

  @override
  Future<List<NewAlbumDataModel>> getNewAlbum() async {
    callCount++;

    if (error != null) {
      throw error!;
    }

    return albums;
  }
}

void main() {
  group('NewAlbumRepositoryImpl', () {
    late FakeNewAlbumRemoteDataSource dataSource;
    late NewAlbumRepositoryImpl repository;

    test('maps album and all nested models to domain entities', () async {
      final albums = [
        NewAlbumDataModel(
          id: 1,
          name: 'Test Album',
          imageSource: 'album.jpg',
          singerId: 10,
          isNew: true,
          singer: NewAlbumSingerModel(
            id: 10,
            name: 'Test Singer',
            imageSource: 'singer.jpg',
            isBest: true,
          ),
          musics: [
            NewAlbumMusicsModel(
              id: 100,
              name: 'Test Song',
              isNew: true,
              playCount: 500,
              imageSource: 'song.jpg',
              fileSource: 'song.mp3',
              minute: '3',
              second: '45',
              singerName: 'Test Singer',
              categories: [
                NewAlbumCategoriesModel(
                  id: 20,
                  imageSource: 'category.jpg',
                  title: 'Pop',
                  creationDate: '2026-01-01',
                ),
              ],
              albumId: 1,
              album: NewAlbumAlbumModel(
                id: 1,
                name: 'Nested Album',
                imageSource: 'nested-album.jpg',
                singerId: 10,
                isNew: true,
                singer: NewAlbumSingerModel(
                  id: 10,
                  name: 'Nested Singer',
                  imageSource: 'nested-singer.jpg',
                  isBest: false,
                ),
              ),
              creationDate: '2026-02-01',
              translation: 'Translation',
            ),
          ],
        ),
      ];

      dataSource = FakeNewAlbumRemoteDataSource(albums: albums);
      repository = NewAlbumRepositoryImpl(remoteDataSource: dataSource);

      final result = await repository.getNewAlbum();

      expect(result, hasLength(1));

      final album = result.first;

      expect(album, isA<NewAlbumEntity>());
      expect(album.id, 1);
      expect(album.name, 'Test Album');
      expect(album.imageSource, 'album.jpg');
      expect(album.singerId, 10);
      expect(album.isNew, true);

      expect(album.singer, isA<NewAlbumSingerEntity>());
      expect(album.singer!.id, 10);
      expect(album.singer!.name, 'Test Singer');
      expect(album.singer!.imageSource, 'singer.jpg');
      expect(album.singer!.isBest, true);

      expect(album.musics, hasLength(1));

      final music = album.musics!.first;

      expect(music, isA<NewAlbumMusicEntity>());
      expect(music.id, 100);
      expect(music.name, 'Test Song');
      expect(music.isNew, true);
      expect(music.playCount, 500);
      expect(music.imageSource, 'song.jpg');
      expect(music.fileSource, 'song.mp3');
      expect(music.minute, '3');
      expect(music.second, '45');
      expect(music.singerName, 'Test Singer');
      expect(music.albumId, 1);
      expect(music.creationDate, '2026-02-01');
      expect(music.translation, 'Translation');

      expect(music.categories, hasLength(1));

      final category = music.categories!.first;

      expect(category, isA<NewAlbumCategoryEntity>());
      expect(category.id, 20);
      expect(category.imageSource, 'category.jpg');
      expect(category.title, 'Pop');
      expect(category.creationDate, '2026-01-01');

      expect(music.album, isA<NewAlbumMusicAlbumEntity>());
      expect(music.album!.id, 1);
      expect(music.album!.name, 'Nested Album');
      expect(music.album!.imageSource, 'nested-album.jpg');
      expect(music.album!.singerId, 10);
      expect(music.album!.isNew, true);

      expect(music.album!.singer, isA<NewAlbumSingerEntity>());
      expect(music.album!.singer!.name, 'Nested Singer');
      expect(music.album!.singer!.isBest, false);

      expect(dataSource.callCount, 1);
    });

    test('returns empty list when remote data source returns empty list',
        () async {
      dataSource = FakeNewAlbumRemoteDataSource();
      repository = NewAlbumRepositoryImpl(remoteDataSource: dataSource);

      final result = await repository.getNewAlbum();

      expect(result, isEmpty);
      expect(dataSource.callCount, 1);
    });

    test('preserves null values when mapping models', () async {
      dataSource = FakeNewAlbumRemoteDataSource(
        albums: [
          NewAlbumDataModel(
            id: 1,
            name: 'Album',
            musics: [
              NewAlbumMusicsModel(
                id: 2,
                name: 'Song',
              ),
            ],
          ),
        ],
      );

      repository = NewAlbumRepositoryImpl(remoteDataSource: dataSource);

      final result = await repository.getNewAlbum();

      final album = result.first;
      final music = album.musics!.first;

      expect(album.singer, isNull);
      expect(album.imageSource, isNull);
      expect(album.musics, hasLength(1));

      expect(music.singerName, isNull);
      expect(music.categories, isNull);
      expect(music.album, isNull);
      expect(music.fileSource, isNull);
      expect(music.translation, isNull);
    });

    test('propagates remote data source exception', () async {
      final exception = Exception('Failed to load new albums');

      dataSource = FakeNewAlbumRemoteDataSource(error: exception);
      repository = NewAlbumRepositoryImpl(remoteDataSource: dataSource);

      await expectLater(
        repository.getNewAlbum(),
        throwsA(same(exception)),
      );

      expect(dataSource.callCount, 1);
    });

    test('maps multiple albums independently', () async {
      dataSource = FakeNewAlbumRemoteDataSource(
        albums: [
          NewAlbumDataModel(id: 1, name: 'Album One'),
          NewAlbumDataModel(id: 2, name: 'Album Two'),
          NewAlbumDataModel(id: 3, name: 'Album Three'),
        ],
      );

      repository = NewAlbumRepositoryImpl(remoteDataSource: dataSource);

      final result = await repository.getNewAlbum();

      expect(result, hasLength(3));
      expect(
        result.map((album) => album.name).toList(),
        ['Album One', 'Album Two', 'Album Three'],
      );
    });
  });
}


