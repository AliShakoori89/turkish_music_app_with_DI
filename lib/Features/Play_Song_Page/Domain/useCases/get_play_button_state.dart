import 'package:ritim/Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';

class GetPlayButtonState {
  final PlayButtonStateRepository repository;

  GetPlayButtonState(this.repository);

  Future<bool> call() {
    return repository.getPlayButtonState();
  }
}