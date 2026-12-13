import '../../Domain/entities/playlist_song_entity.dart';
import '../playlist_song_model.dart';

class PlaylistSongMapper {
  static PlaylistSongEntity toEntity(PlaylistMusicModel model) {
    return PlaylistSongEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      fileSource: model.fileSource,
      minute: model.minute,
      second: model.second,
      categories: model.categories
          ?.map(
            (category) => PlaylistCategoryEntity(
              id: category.id,
              imageSource: category.imageSource,
              title: category.title,
              musics: category.musics == null
                  ? null
                  : List<String>.from(category.musics!),
              creationDate: category.creationDate,
            ),
          )
          .toList(),
      singerName: model.singerName,
      albumId: model.albumId,
      album: model.album == null
          ? null
          : PlaylistAlbumEntity(
              id: model.album!.id,
              name: model.album!.name,
              imageSource: model.album!.imageSource,
              singerId: model.album!.singerId,
              isNew: model.album!.isNew,
              singer: model.album!.singer == null
                  ? null
                  : PlaylistSingerEntity(
                      id: model.album!.singer!.id,
                      name: model.album!.singer!.name,
                      imageSource: model.album!.singer!.imageSource,
                      isBest: model.album!.singer!.isBest,
                    ),
              musics: model.album!.musics == null
                  ? null
                  : List<String>.from(model.album!.musics!),
            ),
      translation: model.translation,
    );
  }

  static PlaylistMusicModel toModel(PlaylistSongEntity entity) {
    return PlaylistMusicModel(
      id: entity.id,
      name: entity.name,
      imageSource: entity.imageSource,
      fileSource: entity.fileSource,
      minute: entity.minute,
      second: entity.second,
      categories: entity.categories
          ?.map(
            (category) => PlaylistCategoriesModel(
              id: category.id,
              imageSource: category.imageSource,
              title: category.title,
              musics: category.musics == null
                  ? null
                  : List<String>.from(category.musics!),
              creationDate: category.creationDate,
            ),
          )
          .toList(),
      singerName: entity.singerName,
      albumId: entity.albumId,
      album: entity.album == null
          ? null
          : PlaylistAlbumModel(
              id: entity.album!.id,
              name: entity.album!.name,
              imageSource: entity.album!.imageSource,
              singerId: entity.album!.singerId,
              isNew: entity.album!.isNew,
              singer: entity.album!.singer == null
                  ? null
                  : PlaylistSingerModel(
                      id: entity.album!.singer!.id,
                      name: entity.album!.singer!.name,
                      imageSource: entity.album!.singer!.imageSource,
                      isBest: entity.album!.singer!.isBest,
                    ),
              musics: entity.album!.musics == null
                  ? null
                  : List<String>.from(entity.album!.musics!),
            ),
      translation: entity.translation,
    );
  }
}
