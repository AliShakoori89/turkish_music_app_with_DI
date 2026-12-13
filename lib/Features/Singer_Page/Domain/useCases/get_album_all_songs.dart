import '../repositories/album_repository.dart';
import '../../Data/models/album_model.dart';

class GetAlbumAllSongs {
  final AlbumRepository repository;

  GetAlbumAllSongs(this.repository);

  Future<List<AlbumDataMusicModel>> call(int albumID) {
    return repository.getAlbumAllSongsByID(albumID);
  }
}
