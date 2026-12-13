abstract class PrivacyRepository {
  Future<bool> getPrivacyAgreement();

  Future<void> acceptPrivacyPolicy();
}
