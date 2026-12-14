
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/mini_player_model.dart';

class MiniPlayerLocalDataSource {
  static const String _lastSongKey = 'lastSong';

  Future<void> saveSong(MiniPlayerModel song) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _lastSongKey,
      jsonEncode(song.toJson()),
    );
  }

  Future<MiniPlayerModel?> loadSong() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_lastSongKey);

    if (json == null) return null;

    final decoded = jsonDecode(json) as Map<String, dynamic>;

    return MiniPlayerModel.fromJson(decoded);
  }
}
