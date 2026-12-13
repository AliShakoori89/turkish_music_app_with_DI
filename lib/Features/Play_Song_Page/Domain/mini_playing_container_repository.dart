import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../Data/mini_player_model.dart';

class MiniPlayerRepo {
  static final MiniPlayerRepo _miniPlayer = MiniPlayerRepo._internal();
  factory MiniPlayerRepo() {
    return _miniPlayer;
  }
  MiniPlayerRepo._internal();

  final StreamController<bool> _miniPlayerController =
      StreamController<bool>.broadcast();

  Stream<bool> getMiniPlayerStream() => _miniPlayerController.stream;

  MiniPlayerModel? song;

  // -------------------------
  // SAVE MODEL TO STORAGE
  // -------------------------
  Future<void> saveToMiniPlayer(MiniPlayerModel s) async {
    song = s;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("lastSong", jsonEncode(s.toJson()));

    _miniPlayerController.add(true);
  }

  // -------------------------
  // LOAD MODEL FROM STORAGE
  // -------------------------
  Future<void> loadLastSong() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey("lastSong")) return;

    final data = jsonDecode(prefs.getString("lastSong")!);

    song = MiniPlayerModel.fromJson(data);

    _miniPlayerController.add(true);
  }

  void dispose() {
    _miniPlayerController.close();
  }
}
