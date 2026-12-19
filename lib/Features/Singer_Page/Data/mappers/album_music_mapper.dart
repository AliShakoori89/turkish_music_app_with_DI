import '../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import '../models/album_model.dart';

class AlbumMusicMapper {
  static List<MiniPlayerSongEntity> toMiniPlayerSongs(
    List<AlbumDataMusicModel> songs,
  ) {
    return songs.map((song) {
      return MiniPlayerSongEntity(
        id: song.id,
        name: song.name,
        imageSource: song.imageSource,
        fileSource: song.fileSource,
        minute: song.minute,
        second: song.second,
        singerName: song.singerName,
        categories: song.categories?.map((category) {
          return MiniPlayerCategoryEntity(
            id: category.id,
            imageSource: category.imageSource,
            title: category.title,
            musics: category.musics,
            creationDate: category.creationDate,
          );
        }).toList(),
        albumId: song.albumId,
        album: song.album,
        translation: song.translation,
      );
    }).toList();
  }
}
