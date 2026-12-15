
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Play_Song_Page/Data/mappers/mini_player_mapper.dart';
import 'package:ritim/Features/Play_Song_Page/Data/models/mini_player_model.dart';
import 'package:ritim/Features/Play_Song_Page/Data/models/mini_player_song_model.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/entities/mini_player_entity.dart';

void main() {
  group('MiniPlayerMapper', () {
    final model = MiniPlayerModel(
      songID: 1,
      songName: 'Test Song',
      songsSingerName: 'Test Singer',
      songImagePath: 'image.jpg',
      songFilePath: 'song.mp3',
      minute: '3',
      second: '30',
      categoryID: 2,
      albumID: 3,
      translation: 'Translation',
      songList: [
        MiniPlayerSongModel(
          id: 10,
          name: 'Album Song',
          imageSource: 'album.jpg',
          fileSource: 'album.mp3',
          minute: '4',
          second: '20',
          singerName: 'Singer',
          albumId: 3,
          album: 'Album',
          translation: 'Song Translation',
          categories: [
            MiniPlayerCategoryModel(
              id: 5,
              imageSource: 'category.jpg',
              title: 'Category',
              musics: ['10'],
              creationDate: '2026-01-01',
            ),
          ],
        ),
      ],
    );

    test('should convert MiniPlayerModel to MiniPlayerEntity', () {
      final result = MiniPlayerMapper.toEntity(model);

      expect(result, isA<MiniPlayerEntity>());
      expect(result.songID, model.songID);
      expect(result.songName, model.songName);
      expect(result.songList, hasLength(1));
      expect(result.songList!.first.name, 'Album Song');
      expect(result.songList!.first.categories!.first.title, 'Category');
    });

    test('should convert MiniPlayerEntity to MiniPlayerModel', () {
      final entity = MiniPlayerMapper.toEntity(model);

      final result = MiniPlayerMapper.toModel(entity);

      expect(result, isA<MiniPlayerModel>());
      expect(result.songID, model.songID);
      expect(result.songName, model.songName);
      expect(result.songList, hasLength(1));
      expect(result.songList!.first.name, 'Album Song');
      expect(
        result.songList!.first.categories!.first.title,
        'Category',
      );
    });

    test('should preserve null songList when converting in both directions', () {
      final modelWithoutSongs = MiniPlayerModel(
        songID: 1,
        songName: 'Test Song',
        songsSingerName: 'Test Singer',
        songImagePath: 'image.jpg',
        songFilePath: 'song.mp3',
        minute: '3',
        second: '30',
        categoryID: 2,
        albumID: 3,
        songList: null,
        translation: null,
      );

      final entity = MiniPlayerMapper.toEntity(modelWithoutSongs);
      final result = MiniPlayerMapper.toModel(entity);

      expect(entity.songList, isNull);
      expect(result.songList, isNull);
      expect(result.translation, isNull);
    });
  });
}
