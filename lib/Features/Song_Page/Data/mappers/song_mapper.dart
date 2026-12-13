import '../../../Play_Song_Page/Data/song_model.dart';
import '../../Domain/entities/song_entity.dart';
import '../../Domain/entities/song_details_entity.dart';

class SongMapper {
  const SongMapper._();

  static SongEntity toEntity(SongDataModel model) {
    return SongEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      fileSource: model.fileSource,
      minute: model.minute,
      second: model.second,
      singerName: model.singerName,
      translation: model.translation,
    );
  }

  static SongDetailsEntity toDetailsEntity(SongDataModel model) {
    return SongDetailsEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      fileSource: model.fileSource,
      minute: model.minute,
      second: model.second,
      singerName: model.singerName,
      albumId: model.albumId,
    );
  }
}
