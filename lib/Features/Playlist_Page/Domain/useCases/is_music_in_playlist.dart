import '../repositories/play_list_repository.dart';

class IsMusicInPlaylist {
  const IsMusicInPlaylist(this._repository);

  final PlayListRepository _repository;

  Future<bool> call(int id) {
    return _repository.isMusicInPlaylist(id);
  }
}
