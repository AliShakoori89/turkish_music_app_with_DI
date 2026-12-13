import 'package:shared_preferences/shared_preferences.dart';

class PrivacyLocalDataSource {
  final Future<SharedPreferences> Function() _getPreferences;

  PrivacyLocalDataSource({
    Future<SharedPreferences> Function()? getPreferences,
  }) : _getPreferences = getPreferences ?? SharedPreferences.getInstance;

  Future<bool> getPrivacyAgreement() async {
    final preferences = await _getPreferences();
    return preferences.getBool('isAgreed') ?? false;
  }

  Future<void> acceptPrivacyPolicy() async {
    final preferences = await _getPreferences();
    await preferences.setBool('isAgreed', true);
  }
}
