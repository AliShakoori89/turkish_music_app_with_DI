import 'package:shared_preferences/shared_preferences.dart';

class CurrentSongLocalDataSource {
  Future<void> saveCurrentSong({
    required int songId,
    required int albumId,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('songID', songId);
    await prefs.setInt('albumID', albumId);
  }
}