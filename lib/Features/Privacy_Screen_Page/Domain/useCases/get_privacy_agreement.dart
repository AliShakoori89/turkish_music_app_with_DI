import '../repositories/privacy_repository.dart';

class GetPrivacyAgreement {
  final PrivacyRepository repository;

  GetPrivacyAgreement(this.repository);

  Future<bool> call() {
    return repository.getPrivacyAgreement();
  }
}
