import '../entities/new_album_entity.dart';

abstract class NewAlbumRepository {
  Future<List<NewAlbumEntity>> getNewAlbum();
}
