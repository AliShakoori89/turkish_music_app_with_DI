
import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/repositories/loop_button_state_repository_impl.dart';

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
  late LoopButtonStateRepositoryImpl repository;

  setUp(() {
    dataSource = FakeButtonStateLocalDataSource();
    repository = LoopButtonStateRepositoryImpl(
      localDataSource: dataSource,
    );
  });

  group('getLoopButtonState', () {
    test('returns value from local data source', () async {
      dataSource.loopButtonState = true;

      final result = await repository.getLoopButtonState();

      expect(result, true);
    });

    test('returns false when local value is false', () async {
      final result = await repository.getLoopButtonState();

      expect(result, false);
    });
  });

  group('setLoopButtonState', () {
    test('delegates true value to local data source', () async {
      await repository.setLoopButtonState(true);

      expect(dataSource.loopButtonState, true);
    });

    test('delegates false value to local data source', () async {
      dataSource.loopButtonState = true;

      await repository.setLoopButtonState(false);

      expect(dataSource.loopButtonState, false);
    });
  });
}
