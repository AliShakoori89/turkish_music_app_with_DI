
import '../entities/mini_player_entity.dart';

abstract interface class MiniPlayerRepository {
  MiniPlayerEntity? get song;

  Stream<bool> getMiniPlayerStream();

  Future<void> saveToMiniPlayer(MiniPlayerEntity song);

  Future<void> loadLastSong();
}
