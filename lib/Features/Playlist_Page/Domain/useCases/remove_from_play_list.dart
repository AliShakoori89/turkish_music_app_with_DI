import '../repositories/play_list_repository.dart';

class RemoveFromPlayList {
  const RemoveFromPlayList(this._repository);

  final PlayListRepository _repository;

  Future<bool> call(int musicID) {
    return _repository.removeFromPlayList(musicID);
  }
}
