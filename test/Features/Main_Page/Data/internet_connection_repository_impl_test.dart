import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Main_Page/Data/dataSources/internet_connection_data_source.dart';
import 'package:ritim/Features/Main_Page/Data/repositories/internet_connection_repository_impl.dart';

void main() {
  group('InternetConnectionRepositoryImpl', () {
    test('should return true when DataSource returns true', () async {
      final dataSource = InternetConnectionDataSource(
        hasConnection: () async => true,
      );

      final repository = InternetConnectionRepositoryImpl(
        dataSource: dataSource,
      );

      final result = await repository.checkInternetConnection();

      expect(result, isTrue);
    });

    test('should return false when DataSource returns false', () async {
      final dataSource = InternetConnectionDataSource(
        hasConnection: () async => false,
      );

      final repository = InternetConnectionRepositoryImpl(
        dataSource: dataSource,
      );

      final result = await repository.checkInternetConnection();

      expect(result, isFalse);
    });

    test('should propagate DataSource exceptions', () async {
      final dataSource = InternetConnectionDataSource(
        hasConnection: () async {
          throw Exception('Connection check failed');
        },
      );

      final repository = InternetConnectionRepositoryImpl(
        dataSource: dataSource,
      );

      expect(
        () => repository.checkInternetConnection(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
