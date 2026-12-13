abstract class PlayButtonStateRepository {
  Future<bool> getPlayButtonState();

  Future<void> setPlayButtonState(bool value);
}