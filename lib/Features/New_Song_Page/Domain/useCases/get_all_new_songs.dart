import '../entities/new_song_entity.dart';
import '../repositories/new_song_repository.dart';

class GetAllNewSongs {
  final NewSongRepository _repository;

  GetAllNewSongs(this._repository);

  Future<List<NewSongEntity>> call() {
    return _repository.getAllNewMusic();
  }
}
