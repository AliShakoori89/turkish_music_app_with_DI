import 'package:ritim/Features/Main_Page/Data/dataSources/internet_connection_data_source.dart';
import 'package:ritim/Features/Main_Page/Domain/repositories/internet_connection_repository.dart';

class InternetConnectionRepositoryImpl implements InternetConnectionRepository {
  final InternetConnectionDataSource dataSource;

  InternetConnectionRepositoryImpl({
    required this.dataSource,
  });

  @override
  Future<bool> checkInternetConnection() {
    return dataSource.checkInternetConnection();
  }
}
