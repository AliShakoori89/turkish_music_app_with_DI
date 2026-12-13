import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Main_Page/Data/dataSources/internet_connection_data_source.dart';

void main() {
  group('InternetConnectionDataSource', () {
    test('should return true when internet is available', () async {
      final dataSource = InternetConnectionDataSource(
        hasConnection: () async => true,
      );

      final result = await dataSource.checkInternetConnection();

      expect(result, isTrue);
    });

    test('should return false when internet is unavailable', () async {
      final dataSource = InternetConnectionDataSource(
        hasConnection: () async => false,
      );

      final result = await dataSource.checkInternetConnection();

      expect(result, isFalse);
    });

    test('should propagate checker exceptions', () async {
      final dataSource = InternetConnectionDataSource(
        hasConnection: () async {
          throw Exception('Connection check failed');
        },
      );

      expect(
        () => dataSource.checkInternetConnection(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
