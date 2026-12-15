
import '../../Domain/entities/mini_player_entity.dart';
import '../models/mini_player_model.dart';
import '../models/mini_player_song_model.dart';

class MiniPlayerMapper {
  static MiniPlayerEntity toEntity(MiniPlayerModel model) {
    return MiniPlayerEntity(
      songID: model.songID,
      songName: model.songName,
      songsSingerName: model.songsSingerName,
      songImagePath: model.songImagePath,
      songFilePath: model.songFilePath,
      minute: model.minute,
      second: model.second,
      categoryID: model.categoryID,
      albumID: model.albumID,
      translation: model.translation,
      songList: model.songList
          ?.map(
            (song) => MiniPlayerSongEntity(
          id: song.id,
          name: song.name,
          imageSource: song.imageSource,
          fileSource: song.fileSource,
          minute: song.minute,
          second: song.second,
          singerName: song.singerName,
          categories: song.categories
              ?.map(
                (category) => MiniPlayerCategoryEntity(
              id: category.id,
              imageSource: category.imageSource,
              title: category.title,
              musics: category.musics,
              creationDate: category.creationDate,
            ),
          )
              .toList(),
          albumId: song.albumId,
          album: song.album,
          translation: song.translation,
        ),
      )
          .toList(),
    );
  }

  static MiniPlayerModel toModel(MiniPlayerEntity entity) {
    return MiniPlayerModel(
      songID: entity.songID,
      songName: entity.songName,
      songsSingerName: entity.songsSingerName,
      songImagePath: entity.songImagePath,
      songFilePath: entity.songFilePath,
      minute: entity.minute,
      second: entity.second,
      categoryID: entity.categoryID,
      albumID: entity.albumID,
      translation: entity.translation,
      songList: entity.songList
          ?.map(
            (song) => MiniPlayerSongModel(
          id: song.id,
          name: song.name,
          imageSource: song.imageSource,
          fileSource: song.fileSource,
          minute: song.minute,
          second: song.second,
          singerName: song.singerName,
          categories: song.categories
              ?.map(
                (category) => MiniPlayerCategoryModel(
              id: category.id,
              imageSource: category.imageSource,
              title: category.title,
              musics: category.musics,
              creationDate: category.creationDate,
            ),
          )
              .toList(),
          albumId: song.albumId,
          album: song.album,
          translation: song.translation,
        ),
      )
          .toList(),
    );
  }
}
