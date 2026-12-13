abstract class LoopButtonStateRepository {
  Future<bool> getLoopButtonState();

  Future<void> setLoopButtonState(bool value);
}