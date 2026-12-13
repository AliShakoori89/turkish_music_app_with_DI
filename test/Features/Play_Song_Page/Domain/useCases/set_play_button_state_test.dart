import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_play_button_state.dart';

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
  late SetPlayButtonState useCase;

  setUp(() {
    repository = FakePlayButtonStateRepository();
    useCase = SetPlayButtonState(repository);
  });

  test('sets play button state to false', () async {
    await useCase(false);

    expect(repository.value, false);
  });

  test('sets play button state to true', () async {
    repository.value = false;

    await useCase(true);

    expect(repository.value, true);
  });
}