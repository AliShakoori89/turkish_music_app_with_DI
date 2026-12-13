import '../entities/current_song_entity.dart';

abstract class CurrentSongRepository {
  Future<void> saveCurrentSong(CurrentSongEntity currentSong);
}