import 'package:ritim/Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';

class SetLoopButtonState {
  final LoopButtonStateRepository repository;

  SetLoopButtonState(this.repository);

  Future<void> call(bool value) {
    return repository.setLoopButtonState(value);
  }
}