import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Data/dataSources/privacy_local_data_source.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Data/repositories/privacy_repository_impl.dart';

class FakePrivacyLocalDataSource implements PrivacyLocalDataSource {
  FakePrivacyLocalDataSource({
    this.agreement = false,
    this.error,
  });

  bool agreement;
  final Object? error;

  int getPrivacyAgreementCallCount = 0;
  int acceptPrivacyPolicyCallCount = 0;

  @override
  Future<bool> getPrivacyAgreement() async {
    getPrivacyAgreementCallCount++;

    if (error != null) {
      throw error!;
    }

    return agreement;
  }

  @override
  Future<void> acceptPrivacyPolicy() async {
    acceptPrivacyPolicyCallCount++;

    if (error != null) {
      throw error!;
    }

    agreement = true;
  }
}

void main() {
  group('PrivacyRepositoryImpl', () {
    late FakePrivacyLocalDataSource dataSource;
    late PrivacyRepositoryImpl repository;

    test('returns privacy agreement from local data source', () async {
      dataSource = FakePrivacyLocalDataSource(agreement: true);

      repository = PrivacyRepositoryImpl(
        localDataSource: dataSource,
      );

      final result = await repository.getPrivacyAgreement();

      expect(result, isTrue);
      expect(dataSource.getPrivacyAgreementCallCount, 1);
      expect(dataSource.acceptPrivacyPolicyCallCount, 0);
    });

    test('returns false when privacy agreement is not accepted', () async {
      dataSource = FakePrivacyLocalDataSource(agreement: false);

      repository = PrivacyRepositoryImpl(
        localDataSource: dataSource,
      );

      final result = await repository.getPrivacyAgreement();

      expect(result, isFalse);
      expect(dataSource.getPrivacyAgreementCallCount, 1);
    });

    test('delegates accepting privacy policy to local data source', () async {
      dataSource = FakePrivacyLocalDataSource();

      repository = PrivacyRepositoryImpl(
        localDataSource: dataSource,
      );

      await repository.acceptPrivacyPolicy();

      expect(dataSource.acceptPrivacyPolicyCallCount, 1);
      expect(dataSource.agreement, isTrue);
    });

    test('propagates get privacy agreement exception', () async {
      final exception = Exception('Failed to get privacy agreement');

      dataSource = FakePrivacyLocalDataSource(error: exception);

      repository = PrivacyRepositoryImpl(
        localDataSource: dataSource,
      );

      await expectLater(
        repository.getPrivacyAgreement(),
        throwsA(same(exception)),
      );

      expect(dataSource.getPrivacyAgreementCallCount, 1);
    });

    test('propagates accept privacy policy exception', () async {
      final exception = Exception('Failed to accept privacy policy');

      dataSource = FakePrivacyLocalDataSource(error: exception);

      repository = PrivacyRepositoryImpl(
        localDataSource: dataSource,
      );

      await expectLater(
        repository.acceptPrivacyPolicy(),
        throwsA(same(exception)),
      );

      expect(dataSource.acceptPrivacyPolicyCallCount, 1);
    });
  });
}
