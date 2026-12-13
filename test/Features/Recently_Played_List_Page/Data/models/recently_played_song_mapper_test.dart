import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Play_Song_Page/Data/save_song_model.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Data/models/recently_played_song_mapper.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';

void main() {
  group('RecentlyPlayedSongMapper', () {
    test('should map SaveSongModel to RecentlyPlayedSongEntity', () {
      final model = SaveSongModel(
        id: 12,
        songName: 'Song Name',
        singerName: 'Singer Name',
        imageFilePath: '/images/song.jpg',
        audioFilePath: '/audio/song.mp3',
        audioFileMin: '03',
        audioFileSec: '45',
        audioFileAlbumId: 7,
        albumName: 'Album Name',
        translation: 'Translation',
      );

      final result =
          RecentlyPlayedSongMapper.fromSaveSongModel(model);

      expect(
        result,
        const RecentlyPlayedSongEntity(
          id: 12,
          name: 'Song Name',
          singerName: 'Singer Name',
          imageSource: '/images/song.jpg',
          fileSource: '/audio/song.mp3',
          minute: '03',
          second: '45',
          albumId: 7,
          albumName: 'Album Name',
          translation: 'Translation',
        ),
      );
    });

    test('should map RecentlyPlayedSongEntity to SaveSongModel', () {
      const entity = RecentlyPlayedSongEntity(
        id: 15,
        name: 'Another Song',
        singerName: 'Another Singer',
        imageSource: '/images/another.jpg',
        fileSource: '/audio/another.mp3',
        minute: '04',
        second: '20',
        albumId: 9,
        albumName: 'Another Album',
        translation: 'Another Translation',
      );

      final result =
          RecentlyPlayedSongMapper.toSaveSongModel(entity);

      expect(result.id, 15);
      expect(result.songName, 'Another Song');
      expect(result.singerName, 'Another Singer');
      expect(result.imageFilePath, '/images/another.jpg');
      expect(result.audioFilePath, '/audio/another.mp3');
      expect(result.audioFileMin, '04');
      expect(result.audioFileSec, '20');
      expect(result.audioFileAlbumId, 9);
      expect(result.albumName, 'Another Album');
      expect(result.translation, 'Another Translation');
    });

    test('should preserve null fields in both mapping directions', () {
      final model = SaveSongModel();

      final entity =
          RecentlyPlayedSongMapper.fromSaveSongModel(model);

      expect(
        entity,
        const RecentlyPlayedSongEntity(),
      );

      final mappedModel =
          RecentlyPlayedSongMapper.toSaveSongModel(entity);

      expect(mappedModel.id, isNull);
      expect(mappedModel.songName, isNull);
      expect(mappedModel.singerName, isNull);
      expect(mappedModel.imageFilePath, isNull);
      expect(mappedModel.audioFilePath, isNull);
      expect(mappedModel.audioFileMin, isNull);
      expect(mappedModel.audioFileSec, isNull);
      expect(mappedModel.audioFileAlbumId, isNull);
      expect(mappedModel.albumName, isNull);
      expect(mappedModel.translation, isNull);
    });
  });
}
