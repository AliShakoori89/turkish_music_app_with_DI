import 'package:ritim/Features/Play_Song_Page/Data/save_song_model.dart';

import '../../../../../data/data_base/data_base.dart';
import 'recently_played_local_data_source.dart';

class RecentlyPlayedLocalDataSourceImpl
    implements RecentlyPlayedLocalDataSource {
  RecentlyPlayedLocalDataSourceImpl({
    DatabaseHelper? helper,
  }) : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  @override
  Future<List<SaveSongModel>> getAllRecentlyPlayedSongs() {
    return _helper.getAllRecentlyPlayedSong();
  }

  @override
  Future<void> saveRecentlyPlayedSong(SaveSongModel song) async {
    await _helper.saveRecentlyPlayedSong(song);
  }
}
