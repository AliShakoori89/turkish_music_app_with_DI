
import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_loop_button_state.dart';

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
  late GetLoopButtonState useCase;

  setUp(() {
    repository = FakeLoopButtonStateRepository();
    useCase = GetLoopButtonState(repository);
  });

  test('returns loop button state from repository', () async {
    repository.value = true;

    final result = await useCase();

    expect(result, true);
  });

  test('returns false when loop button is disabled', () async {
    final result = await useCase();

    expect(result, false);
  });
}
