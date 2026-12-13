import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/repositories/privacy_repository.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/useCases/accept_privacy_policy.dart';

class FakePrivacyRepository implements PrivacyRepository {
  FakePrivacyRepository({this.error});

  final Object? error;
  int acceptPrivacyPolicyCallCount = 0;

  @override
  Future<bool> getPrivacyAgreement() async => false;

  @override
  Future<void> acceptPrivacyPolicy() async {
    acceptPrivacyPolicyCallCount++;

    if (error != null) {
      throw error!;
    }
  }
}

void main() {
  group('AcceptPrivacyPolicy', () {
    test('calls repository to accept privacy policy', () async {
      final repository = FakePrivacyRepository();
      final useCase = AcceptPrivacyPolicy(repository);

      await useCase();

      expect(repository.acceptPrivacyPolicyCallCount, 1);
    });

    test('propagates repository exception', () async {
      final exception = Exception('Failed to accept privacy policy');
      final repository = FakePrivacyRepository(error: exception);
      final useCase = AcceptPrivacyPolicy(repository);

      await expectLater(
        useCase(),
        throwsA(same(exception)),
      );

      expect(repository.acceptPrivacyPolicyCallCount, 1);
    });
  });
}
