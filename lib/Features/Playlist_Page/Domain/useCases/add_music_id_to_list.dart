import '../repositories/play_list_repository.dart';

class AddMusicIDToList {
  const AddMusicIDToList(this._repository);

  final PlayListRepository _repository;

  Future<void> call(int id) {
    return _repository.addMusicIDToList(id);
  }
}
