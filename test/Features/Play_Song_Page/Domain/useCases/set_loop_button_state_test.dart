import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_loop_button_state.dart';

class FakeLoopButtonStateRepository
    implements LoopButtonStateRepository {
  bool value = false;

  @override
  Future<bool> getLoopButtonState() async => value;

  @override
  Future<void> setLoopButtonState(bool value) async {
    this.value = value;
  }
}

void main() {
  late FakeLoopButtonStateRepository repository;
  late SetLoopButtonState useCase;

  setUp(() {
    repository = FakeLoopButtonStateRepository();
    useCase = SetLoopButtonState(repository);
  });

  test('sets loop button state to true', () async {
    await useCase(true);

    expect(repository.value, true);
  });

  test('sets loop button state to false', () async {
    repository.value = true;

    await useCase(false);

    expect(repository.value, false);
  });
}