
import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/repositories/play_button_state_repository_impl.dart';

class FakeButtonStateLocalDataSource
    implements ButtonStateLocalDataSource {
  bool loopButtonState = false;
  bool playButtonState = true;

  @override
  Future<bool> getLoopButtonState() async => loopButtonState;

  @override
  Future<void> setLoopButtonState(bool value) async {
    loopButtonState = value;
  }

  @override
  Future<bool> getPlayButtonState() async => playButtonState;

  @override
  Future<void> setPlayButtonState(bool value) async {
    playButtonState = value;
  }
}

void main() {
  late FakeButtonStateLocalDataSource dataSource;
  late PlayButtonStateRepositoryImpl repository;

  setUp(() {
    dataSource = FakeButtonStateLocalDataSource();
    repository = PlayButtonStateRepositoryImpl(
      localDataSource: dataSource,
    );
  });

  group('getPlayButtonState', () {
    test('returns value from local data source', () async {
      dataSource.playButtonState = false;

      final result = await repository.getPlayButtonState();

      expect(result, false);
    });

    test('returns true when local value is true', () async {
      final result = await repository.getPlayButtonState();

      expect(result, true);
    });
  });

  group('setPlayButtonState', () {
    test('delegates true value to local data source', () async {
      dataSource.playButtonState = false;

      await repository.setPlayButtonState(true);

      expect(dataSource.playButtonState, true);
    });

    test('delegates false value to local data source', () async {
      await repository.setPlayButtonState(false);

      expect(dataSource.playButtonState, false);
    });
  });
}
