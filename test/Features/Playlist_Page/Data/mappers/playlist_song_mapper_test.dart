import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Playlist_Page/Data/mappers/playlist_song_mapper.dart';
import 'package:ritim/Features/Playlist_Page/Data/playlist_song_model.dart';
import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';

void main() {
  group('PlaylistSongMapper', () {
    test('should convert PlaylistMusicModel to PlaylistSongEntity', () {
      final model = PlaylistMusicModel(
        id: 10,
        name: 'Test Song',
        imageSource: 'song.jpg',
        fileSource: 'song.mp3',
        minute: '3',
        second: '45',
        singerName: 'Test Singer',
        albumId: 20,
        translation: 'Test Translation',
        categories: [
          PlaylistCategoriesModel(
            id: 1,
            imageSource: 'category.jpg',
            title: 'Test Category',
            musics: ['10', '11'],
            creationDate: '2026-01-01',
          ),
        ],
        album: PlaylistAlbumModel(
          id: 20,
          name: 'Test Album',
          imageSource: 'album.jpg',
          singerId: 30,
          isNew: true,
          musics: ['10', '11'],
          singer: PlaylistSingerModel(
            id: 30,
            name: 'Test Singer',
            imageSource: 'singer.jpg',
            isBest: true,
          ),
        ),
      );

      final entity = PlaylistSongMapper.toEntity(model);

      expect(entity.id, 10);
      expect(entity.name, 'Test Song');
      expect(entity.imageSource, 'song.jpg');
      expect(entity.fileSource, 'song.mp3');
      expect(entity.minute, '3');
      expect(entity.second, '45');
      expect(entity.singerName, 'Test Singer');
      expect(entity.albumId, 20);
      expect(entity.translation, 'Test Translation');

      expect(entity.categories, hasLength(1));
      expect(entity.categories!.first.id, 1);
      expect(entity.categories!.first.title, 'Test Category');
      expect(entity.categories!.first.musics, ['10', '11']);

      expect(entity.album, isNotNull);
      expect(entity.album!.id, 20);
      expect(entity.album!.name, 'Test Album');
      expect(entity.album!.isNew, true);
      expect(entity.album!.musics, ['10', '11']);

      expect(entity.album!.singer, isNotNull);
      expect(entity.album!.singer!.id, 30);
      expect(entity.album!.singer!.name, 'Test Singer');
      expect(entity.album!.singer!.isBest, true);
    });

    test('should convert PlaylistSongEntity to PlaylistMusicModel', () {
      const entity = PlaylistSongEntity(
        id: 10,
        name: 'Test Song',
        imageSource: 'song.jpg',
        fileSource: 'song.mp3',
        minute: '3',
        second: '45',
        singerName: 'Test Singer',
        albumId: 20,
        translation: 'Test Translation',
        categories: [
          PlaylistCategoryEntity(
            id: 1,
            imageSource: 'category.jpg',
            title: 'Test Category',
            musics: ['10', '11'],
            creationDate: '2026-01-01',
          ),
        ],
        album: PlaylistAlbumEntity(
          id: 20,
          name: 'Test Album',
          imageSource: 'album.jpg',
          singerId: 30,
          isNew: true,
          musics: ['10', '11'],
          singer: PlaylistSingerEntity(
            id: 30,
            name: 'Test Singer',
            imageSource: 'singer.jpg',
            isBest: true,
          ),
        ),
      );

      final model = PlaylistSongMapper.toModel(entity);

      expect(model.id, 10);
      expect(model.name, 'Test Song');
      expect(model.imageSource, 'song.jpg');
      expect(model.fileSource, 'song.mp3');
      expect(model.minute, '3');
      expect(model.second, '45');
      expect(model.singerName, 'Test Singer');
      expect(model.albumId, 20);
      expect(model.translation, 'Test Translation');

      expect(model.categories, hasLength(1));
      expect(model.categories!.first.id, 1);
      expect(model.categories!.first.title, 'Test Category');
      expect(model.categories!.first.musics, ['10', '11']);

      expect(model.album, isNotNull);
      expect(model.album!.id, 20);
      expect(model.album!.name, 'Test Album');
      expect(model.album!.isNew, true);
      expect(model.album!.musics, ['10', '11']);

      expect(model.album!.singer, isNotNull);
      expect(model.album!.singer!.id, 30);
      expect(model.album!.singer!.name, 'Test Singer');
      expect(model.album!.singer!.isBest, true);
    });

    test('should preserve null values when converting model to entity', () {
      final model = PlaylistMusicModel();

      final entity = PlaylistSongMapper.toEntity(model);

      expect(entity.id, isNull);
      expect(entity.name, isNull);
      expect(entity.categories, isNull);
      expect(entity.album, isNull);
      expect(entity.translation, isNull);
    });

    test('should preserve null values when converting entity to model', () {
      const entity = PlaylistSongEntity();

      final model = PlaylistSongMapper.toModel(entity);

      expect(model.id, isNull);
      expect(model.name, isNull);
      expect(model.categories, isNull);
      expect(model.album, isNull);
      expect(model.translation, isNull);
    });
  });
}
