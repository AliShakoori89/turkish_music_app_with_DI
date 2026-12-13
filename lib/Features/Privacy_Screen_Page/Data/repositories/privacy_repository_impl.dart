import '../../Domain/repositories/privacy_repository.dart';
import '../dataSources/privacy_local_data_source.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  final PrivacyLocalDataSource localDataSource;

  PrivacyRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<bool> getPrivacyAgreement() {
    return localDataSource.getPrivacyAgreement();
  }

  @override
  Future<void> acceptPrivacyPolicy() {
    return localDataSource.acceptPrivacyPolicy();
  }
}
