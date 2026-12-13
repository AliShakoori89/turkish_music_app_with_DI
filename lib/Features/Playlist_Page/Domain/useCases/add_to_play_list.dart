import '../repositories/play_list_repository.dart';

class AddToPlayList {
  const AddToPlayList(this._repository);

  final PlayListRepository _repository;

  Future<bool> call(int musicID) {
    return _repository.addToPlayList(musicID);
  }
}
