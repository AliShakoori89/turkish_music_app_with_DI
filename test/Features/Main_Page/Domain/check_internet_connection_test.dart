import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Main_Page/Domain/repositories/internet_connection_repository.dart';
import 'package:ritim/Features/Main_Page/Domain/useCases/check_internet_connection.dart';

class FakeInternetConnectionRepository implements InternetConnectionRepository {
  FakeInternetConnectionRepository({
    required this.result,
    this.shouldThrow = false,
  });

  final bool result;
  final bool shouldThrow;

  @override
  Future<bool> checkInternetConnection() async {
    if (shouldThrow) {
      throw Exception('Repository failed');
    }

    return result;
  }
}

void main() {
  group('CheckInternetConnection', () {
    test('should return true when repository returns true', () async {
      final repository = FakeInternetConnectionRepository(result: true);
      final useCase = CheckInternetConnection(repository);

      final result = await useCase();

      expect(result, isTrue);
    });

    test('should return false when repository returns false', () async {
      final repository = FakeInternetConnectionRepository(result: false);
      final useCase = CheckInternetConnection(repository);

      final result = await useCase();

      expect(result, isFalse);
    });

    test('should propagate repository exceptions', () async {
      final repository = FakeInternetConnectionRepository(
        result: false,
        shouldThrow: true,
      );
      final useCase = CheckInternetConnection(repository);

      expect(
        () => useCase(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
