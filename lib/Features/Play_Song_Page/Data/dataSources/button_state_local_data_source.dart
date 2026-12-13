import 'package:shared_preferences/shared_preferences.dart';

class ButtonStateLocalDataSource {
  static const String _loopButtonStateKey = 'loopButtonState';
  static const String _playButtonStateKey = 'playButtonState';

  Future<bool> getLoopButtonState() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_loopButtonStateKey) ?? false;
  }

  Future<void> setLoopButtonState(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_loopButtonStateKey, value);
  }

  Future<bool> getPlayButtonState() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_playButtonStateKey) ?? true;
  }

  Future<void> setPlayButtonState(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_playButtonStateKey, value);
  }
}