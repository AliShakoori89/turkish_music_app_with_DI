import '../entities/recently_played_song_entity.dart';
import '../repositories/recently_play_song_repository.dart';

class SaveRecentlyPlayedSong {
  const SaveRecentlyPlayedSong(this._repository);

  final RecentlyPlaySongRepository _repository;

  Future<void> call(RecentlyPlayedSongEntity song) {
    return _repository.saveRecentlyPlayedSong(song);
  }
}
