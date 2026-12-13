import '../entities/new_song_entity.dart';
import '../repositories/new_song_repository.dart';

class GetNewSongs {
  final NewSongRepository _repository;

  GetNewSongs(this._repository);

  Future<List<NewSongEntity>> call() {
    return _repository.getNewMusic();
  }
}
