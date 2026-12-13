import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';
import '../repositories/play_list_repository.dart';

class GetMusicFromPlayList {
  const GetMusicFromPlayList(this._repository);

  final PlayListRepository _repository;

  Future<List<PlaylistSongEntity>> call() {
    return _repository.getMusicFromPlayList();
  }
}
