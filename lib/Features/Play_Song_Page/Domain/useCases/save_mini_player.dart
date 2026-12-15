import '../entities/mini_player_entity.dart';
import '../repositories/mini_player_repository.dart';

class SaveMiniPlayer {
  const SaveMiniPlayer(this._repository);

  final MiniPlayerRepository _repository;

  Future<void> call(MiniPlayerEntity song) {
    return _repository.saveToMiniPlayer(song);
  }
}
