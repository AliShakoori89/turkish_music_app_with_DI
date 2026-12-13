import 'package:ritim/Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';

class SetPlayButtonState {
  final PlayButtonStateRepository repository;

  SetPlayButtonState(this.repository);

  Future<void> call(bool value) {
    return repository.setPlayButtonState(value);
  }
}