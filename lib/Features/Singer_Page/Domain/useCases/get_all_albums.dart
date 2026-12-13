import '../repositories/album_repository.dart';
import '../../Data/models/album_model.dart';

class GetAllAlbums {
  final AlbumRepository repository;

  GetAllAlbums(this.repository);

  Future<List<AlbumDataModel>> call(String char) {
    return repository.getAllAlbum(char);
  }
}
