import 'package:ritim/Features/Play_Song_Page/Data/save_song_model.dart';
import '../../Domain/entities/recently_played_song_entity.dart';

class RecentlyPlayedSongMapper {
  const RecentlyPlayedSongMapper._();

  static RecentlyPlayedSongEntity fromSaveSongModel(
    SaveSongModel model,
  ) {
    return RecentlyPlayedSongEntity(
      id: model.id,
      name: model.songName,
      singerName: model.singerName,
      imageSource: model.imageFilePath,
      fileSource: model.audioFilePath,
      minute: model.audioFileMin,
      second: model.audioFileSec,
      albumId: model.audioFileAlbumId,
      albumName: model.albumName,
      translation: model.translation,
    );
  }

  static SaveSongModel toSaveSongModel(
    RecentlyPlayedSongEntity entity,
  ) {
    return SaveSongModel(
      id: entity.id,
      songName: entity.name,
      singerName: entity.singerName,
      imageFilePath: entity.imageSource,
      audioFilePath: entity.fileSource,
      audioFileMin: entity.minute,
      audioFileSec: entity.second,
      albumName: entity.albumName,
      audioFileAlbumId: entity.albumId,
      translation: entity.translation,
    );
  }
}
