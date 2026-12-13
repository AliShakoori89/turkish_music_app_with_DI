import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/repositories/privacy_repository.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/useCases/get_privacy_agreement.dart';

class FakePrivacyRepository implements PrivacyRepository {
  FakePrivacyRepository({
    this.agreement = false,
    this.error,
  });

  bool agreement;
  final Object? error;

  int getPrivacyAgreementCallCount = 0;

  @override
  Future<bool> getPrivacyAgreement() async {
    getPrivacyAgreementCallCount++;

    if (error != null) {
      throw error!;
    }

    return agreement;
  }

  @override
  Future<void> acceptPrivacyPolicy() async {}
}

void main() {
  group('GetPrivacyAgreement', () {
    test('returns true when repository reports accepted agreement', () async {
      final repository = FakePrivacyRepository(agreement: true);
      final useCase = GetPrivacyAgreement(repository);

      final result = await useCase();

      expect(result, isTrue);
      expect(repository.getPrivacyAgreementCallCount, 1);
    });

    test('returns false when repository reports unaccepted agreement',
        () async {
      final repository = FakePrivacyRepository(agreement: false);
      final useCase = GetPrivacyAgreement(repository);

      final result = await useCase();

      expect(result, isFalse);
      expect(repository.getPrivacyAgreementCallCount, 1);
    });

    test('propagates repository exception', () async {
      final exception = Exception('Failed to get privacy agreement');
      final repository = FakePrivacyRepository(error: exception);
      final useCase = GetPrivacyAgreement(repository);

      await expectLater(
        useCase(),
        throwsA(same(exception)),
      );

      expect(repository.getPrivacyAgreementCallCount, 1);
    });
  });
}
