import 'package:ritim/Features/Main_Page/Domain/repositories/internet_connection_repository.dart';

class CheckInternetConnection {
  final InternetConnectionRepository repository;

  CheckInternetConnection(this.repository);

  Future<bool> call() {
    return repository.checkInternetConnection();
  }
}
