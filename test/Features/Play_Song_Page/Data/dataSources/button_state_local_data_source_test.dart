
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ritim/Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ButtonStateLocalDataSource dataSource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dataSource = ButtonStateLocalDataSource();
  });

  group('getLoopButtonState', () {
    test('returns false when no saved value exists', () async {
      final result = await dataSource.getLoopButtonState();

      expect(result, false);
    });

    test('returns true when saved value is true', () async {
      SharedPreferences.setMockInitialValues({
        'loopButtonState': true,
      });

      final result = await dataSource.getLoopButtonState();

      expect(result, true);
    });

    test('returns false when saved value is false', () async {
      SharedPreferences.setMockInitialValues({
        'loopButtonState': false,
      });

      final result = await dataSource.getLoopButtonState();

      expect(result, false);
    });
  });

  group('setLoopButtonState', () {
    test('saves true value', () async {
      await dataSource.setLoopButtonState(true);

      expect(await dataSource.getLoopButtonState(), true);
    });

    test('saves false value', () async {
      await dataSource.setLoopButtonState(false);

      expect(await dataSource.getLoopButtonState(), false);
    });
  });

  group('getPlayButtonState', () {
    test('returns true when no saved value exists', () async {
      final result = await dataSource.getPlayButtonState();

      expect(result, true);
    });

    test('returns true when saved value is true', () async {
      SharedPreferences.setMockInitialValues({
        'playButtonState': true,
      });

      final result = await dataSource.getPlayButtonState();

      expect(result, true);
    });

    test('returns false when saved value is false', () async {
      SharedPreferences.setMockInitialValues({
        'playButtonState': false,
      });

      final result = await dataSource.getPlayButtonState();

      expect(result, false);
    });
  });

  group('setPlayButtonState', () {
    test('saves true value', () async {
      await dataSource.setPlayButtonState(true);

      expect(await dataSource.getPlayButtonState(), true);
    });

    test('saves false value', () async {
      await dataSource.setPlayButtonState(false);

      expect(await dataSource.getPlayButtonState(), false);
    });
  });
}
