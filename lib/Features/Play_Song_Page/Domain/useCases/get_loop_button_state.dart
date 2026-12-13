import 'package:ritim/Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';

class GetLoopButtonState {
  final LoopButtonStateRepository repository;

  GetLoopButtonState(this.repository);

  Future<bool> call() {
    return repository.getLoopButtonState();
  }
}