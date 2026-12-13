import 'package:internet_connection_checker/internet_connection_checker.dart';

class InternetConnectionDataSource {
  final Future<bool> Function() _hasConnection;

  InternetConnectionDataSource({
    Future<bool> Function()? hasConnection,
  }) : _hasConnection = hasConnection ?? _checkInternetConnection;

  static Future<bool> _checkInternetConnection() {
    return InternetConnectionChecker().hasConnection;
  }

  Future<bool> checkInternetConnection() {
    return _hasConnection();
  }
}
