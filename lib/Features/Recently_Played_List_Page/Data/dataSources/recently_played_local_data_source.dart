import 'package:ritim/Features/Play_Song_Page/Data/save_song_model.dart';

abstract interface class RecentlyPlayedLocalDataSource {
  Future<List<SaveSongModel>> getAllRecentlyPlayedSongs();

  Future<void> saveRecentlyPlayedSong(SaveSongModel song);
}
