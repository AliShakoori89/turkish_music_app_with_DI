import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Playlist_Page/Data/playlist_song_model.dart';

void main() {
  group('PlaylistModel', () {
    test('should parse playlist JSON with nested data', () {
      final model = PlaylistModel.fromJson({
        'success': true,
        'message': 'Success',
        'lastPage': 2,
        'data': {
          'id': 10,
          'userId': 20,
          'musics': [
            {
              'id': 1,
              'name': 'Song One',
              'imageSource': 'image.jpg',
              'fileSource': 'song.mp3',
              'minute': '03',
              'second': '45',
              'categories': [
                {
                  'id': 5,
                  'imageSource': 'category.jpg',
                  'title': 'Pop',
                  'musics': ['1', '2'],
                  'creationDate': '2026-01-01',
                }
              ],
              'singerName': 'Singer One',
              'albumId': 7,
              'album': {
                'id': 7,
                'name': 'Album One',
                'imageSource': 'album.jpg',
                'singerId': 3,
                'isNew': true,
                'musics': ['1', '2'],
                'singer': {
                  'id': 3,
                  'name': 'Singer One',
                  'imageSource': 'singer.jpg',
                  'isBest': true,
                },
              },
              'translation': 'Translation',
            }
          ],
          'newMusics': [
            {
              'id': 2,
              'name': 'New Song',
              'minute': '04',
              'second': '10',
              'imageSource': 'new.jpg',
              'fileSource': 'new.mp3',
              'singerId': 3,
              'singer': {
                'id': 3,
                'name': 'Singer One',
                'imageSource': 'singer.jpg',
                'isBest': true,
              },
            }
          ],
        },
      });

      expect(model.success, isTrue);
      expect(model.message, 'Success');
      expect(model.lastPage, 2);

      expect(model.data?.id, 10);
      expect(model.data?.userId, 20);

      expect(model.data?.musics, hasLength(1));
      expect(model.data?.musics?.first.name, 'Song One');
      expect(model.data?.musics?.first.categories?.first.title, 'Pop');
      expect(model.data?.musics?.first.album?.name, 'Album One');
      expect(
        model.data?.musics?.first.album?.singer?.name,
        'Singer One',
      );

      expect(model.data?.newMusics, hasLength(1));
      expect(model.data?.newMusics?.first.name, 'New Song');
      expect(model.data?.newMusics?.first.singer?.name, 'Singer One');
    });

    test('should parse null data', () {
      final model = PlaylistModel.fromJson({
        'data': null,
        'success': false,
        'message': 'Not found',
        'lastPage': null,
      });

      expect(model.data, isNull);
      expect(model.success, isFalse);
      expect(model.message, 'Not found');
      expect(model.lastPage, isNull);
    });

    test('should serialize playlist model to JSON', () {
      final model = PlaylistModel(
        success: true,
        message: 'Success',
        lastPage: 1,
        data: PlayListDataModel(
          id: 10,
          userId: 20,
          musics: [
            PlaylistMusicModel(
              id: 1,
              name: 'Song One',
              categories: [
                PlaylistCategoriesModel(
                  id: 5,
                  title: 'Pop',
                  musics: ['1'],
                ),
              ],
            ),
          ],
          newMusics: [
            NewMusics(id: 2, name: 'New Song'),
          ],
        ),
      );

      final json = model.toJson();

      expect(json['success'], true);
      expect(json['message'], 'Success');
      expect(json['lastPage'], 1);
      expect(json['data']['id'], 10);
      expect(json['data']['userId'], 20);
      expect(json['data']['musics'][0]['name'], 'Song One');
      expect(
        json['data']['musics'][0]['categories'][0]['title'],
        'Pop',
      );
      expect(json['data']['newMusics'][0]['name'], 'New Song');
    });
  });

  group('PlayListDataModel', () {
    test('should parse empty music lists', () {
      final model = PlayListDataModel.fromJson({
        'id': 1,
        'userId': 2,
        'musics': [],
        'newMusics': [],
      });

      expect(model.id, 1);
      expect(model.userId, 2);
      expect(model.musics, isEmpty);
      expect(model.newMusics, isEmpty);
    });

    test('should keep nullable lists when keys are absent', () {
      final model = PlayListDataModel.fromJson({
        'id': 1,
        'userId': 2,
      });

      expect(model.musics, isNull);
      expect(model.newMusics, isNull);
    });
  });

  group('PlaylistMusicModel', () {
    test('should parse all fields and nested objects', () {
      final model = PlaylistMusicModel.fromJson({
        'id': 1,
        'name': 'Song',
        'imageSource': 'image.jpg',
        'fileSource': 'song.mp3',
        'minute': '03',
        'second': '30',
        'categories': [
          {
            'id': 5,
            'imageSource': 'category.jpg',
            'title': 'Pop',
            'musics': ['1', '2'],
            'creationDate': '2026-01-01',
          },
        ],
        'singerName': 'Singer',
        'albumId': 7,
        'album': {
          'id': 7,
          'name': 'Album',
          'singerId': 3,
          'isNew': true,
          'musics': ['1'],
        },
        'translation': 'Translated text',
      });

      expect(model.id, 1);
      expect(model.name, 'Song');
      expect(model.imageSource, 'image.jpg');
      expect(model.fileSource, 'song.mp3');
      expect(model.minute, '03');
      expect(model.second, '30');
      expect(model.categories?.first.musics, ['1', '2']);
      expect(model.singerName, 'Singer');
      expect(model.albumId, 7);
      expect(model.album?.name, 'Album');
      expect(model.translation, 'Translated text');
    });

    test('should parse missing optional fields', () {
      final model = PlaylistMusicModel.fromJson({
        'id': 1,
        'name': 'Song',
      });

      expect(model.id, 1);
      expect(model.name, 'Song');
      expect(model.categories, isNull);
      expect(model.album, isNull);
      expect(model.translation, isNull);
    });
  });

  group('PlaylistCategoriesModel', () {
    test('should parse and serialize category fields', () {
      final model = PlaylistCategoriesModel.fromJson({
        'id': 5,
        'imageSource': 'category.jpg',
        'title': 'Pop',
        'musics': ['1', '2'],
        'creationDate': '2026-01-01',
      });

      expect(model.id, 5);
      expect(model.title, 'Pop');
      expect(model.musics, ['1', '2']);

      expect(model.toJson(), {
        'id': 5,
        'imageSource': 'category.jpg',
        'title': 'Pop',
        'musics': ['1', '2'],
        'creationDate': '2026-01-01',
      });
    });
  });

  group('PlaylistAlbumModel', () {
    test('should parse album and nested singer', () {
      final model = PlaylistAlbumModel.fromJson({
        'id': 7,
        'name': 'Album',
        'imageSource': 'album.jpg',
        'singerId': 3,
        'isNew': true,
        'musics': ['1', '2'],
        'singer': {
          'id': 3,
          'name': 'Singer',
          'imageSource': 'singer.jpg',
          'isBest': true,
        },
      });

      expect(model.id, 7);
      expect(model.name, 'Album');
      expect(model.singerId, 3);
      expect(model.isNew, isTrue);
      expect(model.musics, ['1', '2']);
      expect(model.singer?.name, 'Singer');
      expect(model.singer?.isBest, isTrue);
    });
  });

  group('PlaylistSingerModel', () {
    test('should parse and serialize singer fields', () {
      final model = PlaylistSingerModel.fromJson({
        'id': 3,
        'name': 'Singer',
        'imageSource': 'singer.jpg',
        'isBest': true,
      });

      expect(model.id, 3);
      expect(model.name, 'Singer');
      expect(model.imageSource, 'singer.jpg');
      expect(model.isBest, isTrue);

      expect(model.toJson(), {
        'id': 3,
        'name': 'Singer',
        'imageSource': 'singer.jpg',
        'isBest': true,
      });
    });
  });

  group('NewMusics', () {
    test('should parse new music and nested singer', () {
      final model = NewMusics.fromJson({
        'id': 2,
        'name': 'New Song',
        'minute': '04',
        'second': '10',
        'imageSource': 'new.jpg',
        'fileSource': 'new.mp3',
        'singerId': 3,
        'singer': {
          'id': 3,
          'name': 'Singer',
          'imageSource': 'singer.jpg',
          'isBest': true,
        },
      });

      expect(model.id, 2);
      expect(model.name, 'New Song');
      expect(model.minute, '04');
      expect(model.second, '10');
      expect(model.singerId, 3);
      expect(model.singer?.name, 'Singer');
    });

    test('should serialize new music', () {
      final model = NewMusics(
        id: 2,
        name: 'New Song',
        minute: '04',
        second: '10',
        singerId: 3,
        singer: PlaylistSingerModel(
          id: 3,
          name: 'Singer',
          isBest: true,
        ),
      );

      final json = model.toJson();

      expect(json['id'], 2);
      expect(json['name'], 'New Song');
      expect(json['singerId'], 3);
      expect(json['singer']['name'], 'Singer');
    });
  });
}
