
import 'package:ritim/Features/Play_Song_Page/Data/models/mini_player_model.dart';

abstract interface class MiniPlayerRepository {
  MiniPlayerModel? get song;

  Stream<bool> getMiniPlayerStream();

  Future<void> saveToMiniPlayer(MiniPlayerModel song);

  Future<void> loadLastSong();
}
