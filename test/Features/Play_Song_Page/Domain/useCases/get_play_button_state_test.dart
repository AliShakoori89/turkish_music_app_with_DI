import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_play_button_state.dart';

class FakePlayButtonStateRepository
    implements PlayButtonStateRepository {
  bool value = true;

  @override
  Future<bool> getPlayButtonState() async => value;

  @override
  Future<void> setPlayButtonState(bool value) async {
    this.value = value;
  }
}

void main() {
  late FakePlayButtonStateRepository repository;
  late GetPlayButtonState useCase;

  setUp(() {
    repository = FakePlayButtonStateRepository();
    useCase = GetPlayButtonState(repository);
  });

  test('returns play button state from repository', () async {
    repository.value = false;

    final result = await useCase();

    expect(result, false);
  });

  test('returns true when play button is enabled', () async {
    final result = await useCase();

    expect(result, true);
  });
}