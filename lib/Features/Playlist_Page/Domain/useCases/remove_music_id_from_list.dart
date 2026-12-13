import '../repositories/play_list_repository.dart';

class RemoveMusicIDFromList {
  const RemoveMusicIDFromList(this._repository);

  final PlayListRepository _repository;

  Future<void> call(int id) {
    return _repository.removeMusicIDFromList(id);
  }
}
