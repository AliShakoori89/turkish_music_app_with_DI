import 'package:ritim/data/data_base/models/save_song_model.dart';

abstract interface class RecentlyPlayedLocalDataSource {
  Future<List<SaveSongModel>> getAllRecentlyPlayedSongs();

  Future<void> saveRecentlyPlayedSong(SaveSongModel song);
}
