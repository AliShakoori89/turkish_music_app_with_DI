import '../repositories/privacy_repository.dart';

class AcceptPrivacyPolicy {
  final PrivacyRepository repository;

  AcceptPrivacyPolicy(this.repository);

  Future<void> call() {
    return repository.acceptPrivacyPolicy();
  }
}
