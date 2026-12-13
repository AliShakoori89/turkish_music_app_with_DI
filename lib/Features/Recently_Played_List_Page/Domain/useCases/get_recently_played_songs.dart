import '../entities/recently_played_song_entity.dart';
import '../repositories/recently_play_song_repository.dart';

class GetRecentlyPlayedSongs {
  const GetRecentlyPlayedSongs(this._repository);

  final RecentlyPlaySongRepository _repository;

  Future<List<RecentlyPlayedSongEntity>> call() {
    return _repository.getAllSongsRepo();
  }
}
