import '../../Domain/entities/new_song_entity.dart';
import 'new_song_model.dart';

extension NewSongDataModelMapper on NewSongDataModel {
  NewSongEntity toEntity() {
    return NewSongEntity(
      id: id,
      name: name,
      isNew: isNew,
      playCount: playCount,
      imageSource: imageSource,
      fileSource: fileSource,
      minute: minute,
      second: second,
      singerName: singerName,
      categories: categories?.map((category) => category.toEntity()).toList(),
      albumId: albumId,
      album: album?.toEntity(),
      creationDate: creationDate,
      translation: translation,
    );
  }
}

extension NewSongCategoryModelMapper on NewSongCategoriesModel {
  NewSongCategoryEntity toEntity() {
    return NewSongCategoryEntity(
      id: id,
      imageSource: imageSource,
      title: title,
      creationDate: creationDate,
    );
  }
}

extension NewSongAlbumModelMapper on NewSongAlbumModel {
  NewSongAlbumEntity toEntity() {
    return NewSongAlbumEntity(
      id: id,
      name: name,
      imageSource: imageSource,
      singerId: singerId,
      isNew: isNew,
      singer: singer?.toEntity(),
    );
  }
}

extension NewSongSingerModelMapper on NewSongSingerModel {
  NewSongSingerEntity toEntity() {
    return NewSongSingerEntity(
      id: id,
      name: name,
      imageSource: imageSource,
      isBest: isBest,
    );
  }
}
