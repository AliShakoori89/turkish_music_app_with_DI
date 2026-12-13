import '../entities/current_song_entity.dart';
import '../repositories/current_song_repository.dart';

class SaveCurrentSong {
  final CurrentSongRepository repository;

  SaveCurrentSong(this.repository);

  Future<void> call(CurrentSongEntity currentSong) {
    return repository.saveCurrentSong(currentSong);
  }
}