import '../../Data/models/album_model.dart';

abstract class AlbumRepository {
  Future<List<AlbumDataModel>> getAllAlbum(String char);

  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID);

  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(int albumID);
}
