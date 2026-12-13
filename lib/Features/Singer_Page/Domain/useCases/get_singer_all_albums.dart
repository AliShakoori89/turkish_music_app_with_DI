import '../repositories/album_repository.dart';
import '../../Data/models/album_model.dart';

class GetSingerAllAlbums {
  final AlbumRepository repository;

  GetSingerAllAlbums(this.repository);

  Future<List<AlbumDataModel>> call(int singerID) {
    return repository.getSingerAllAlbum(singerID);
  }
}
