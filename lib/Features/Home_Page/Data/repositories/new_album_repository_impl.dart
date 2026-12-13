import '../../Domain/entities/new_album_entity.dart';
import '../../Domain/repositories/new_album_repository.dart';
import '../dataSources/new_album_remote_data_source.dart';
import '../new_album_model.dart';

class NewAlbumRepositoryImpl implements NewAlbumRepository {
  final NewAlbumRemoteDataSource remoteDataSource;

  NewAlbumRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<List<NewAlbumEntity>> getNewAlbum() async {
    final albums = await remoteDataSource.getNewAlbum();

    return albums.map(_mapAlbum).toList();
  }

  NewAlbumEntity _mapAlbum(NewAlbumDataModel model) {
    return NewAlbumEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      singerId: model.singerId,
      isNew: model.isNew,
      singer: model.singer == null ? null : _mapSinger(model.singer!),
      musics: model.musics?.map(_mapMusic).toList(),
    );
  }

  NewAlbumSingerEntity _mapSinger(NewAlbumSingerModel model) {
    return NewAlbumSingerEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      isBest: model.isBest,
    );
  }

  NewAlbumMusicEntity _mapMusic(NewAlbumMusicsModel model) {
    return NewAlbumMusicEntity(
      id: model.id,
      name: model.name,
      isNew: model.isNew,
      playCount: model.playCount,
      imageSource: model.imageSource,
      fileSource: model.fileSource,
      minute: model.minute,
      second: model.second,
      singerName: model.singerName,
      categories: model.categories
          ?.map(
            (category) => NewAlbumCategoryEntity(
              id: category.id,
              imageSource: category.imageSource,
              title: category.title,
              creationDate: category.creationDate,
            ),
          )
          .toList(),
      albumId: model.albumId,
      album: model.album == null
          ? null
          : _mapMusicAlbum(model.album!),
      creationDate: model.creationDate,
      translation: model.translation,
    );
  }

  NewAlbumMusicAlbumEntity _mapMusicAlbum(NewAlbumAlbumModel model) {
    return NewAlbumMusicAlbumEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      singerId: model.singerId,
      isNew: model.isNew,
      singer: model.singer == null ? null : _mapSinger(model.singer!),
    );
  }
}
