import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Data/dataSources/privacy_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PrivacyLocalDataSource dataSource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dataSource = PrivacyLocalDataSource();
  });

  group('getPrivacyAgreement', () {
    test('returns false when privacy agreement has not been saved', () async {
      final result = await dataSource.getPrivacyAgreement();

      expect(result, isFalse);
    });

    test('returns true when privacy agreement has been accepted', () async {
      SharedPreferences.setMockInitialValues({
        'isAgreed': true,
      });

      final result = await dataSource.getPrivacyAgreement();

      expect(result, isTrue);
    });

    test('returns false when saved agreement is false', () async {
      SharedPreferences.setMockInitialValues({
        'isAgreed': false,
      });

      final result = await dataSource.getPrivacyAgreement();

      expect(result, isFalse);
    });
  });

  group('acceptPrivacyPolicy', () {
    test('saves true for isAgreed', () async {
      await dataSource.acceptPrivacyPolicy();

      final preferences = await SharedPreferences.getInstance();

      expect(preferences.getBool('isAgreed'), isTrue);
    });

    test('does not modify other saved preferences', () async {
      SharedPreferences.setMockInitialValues({
        'accessToken': 'test-token',
      });

      await dataSource.acceptPrivacyPolicy();

      final preferences = await SharedPreferences.getInstance();

      expect(preferences.getBool('isAgreed'), isTrue);
      expect(preferences.getString('accessToken'), 'test-token');
    });
  });
}
