import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';

abstract class PlayListRepository {
  Future<bool> addToPlayList(int musicID);

  Future<bool> removeFromPlayList(int musicID);

  Future<List<PlaylistSongEntity>> getMusicFromPlayList();

  Future<void> addMusicIDToList(int id);

  Future<void> removeMusicIDFromList(int id);

  Future<bool> isMusicInPlaylist(int id);
}
