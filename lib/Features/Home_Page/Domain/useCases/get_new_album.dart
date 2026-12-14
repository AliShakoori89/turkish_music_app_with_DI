
import '../entities/new_album_entity.dart';
import '../repositories/new_album_repository.dart';

class GetNewAlbum {
  final NewAlbumRepository _repository;

  GetNewAlbum(this._repository);

  Future<List<NewAlbumEntity>> call() {
    return _repository.getNewAlbum();
  }
}
