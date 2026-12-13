import 'package:ritim/Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';

class LoopButtonStateRepositoryImpl
    implements LoopButtonStateRepository {
  final ButtonStateLocalDataSource localDataSource;

  LoopButtonStateRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<bool> getLoopButtonState() {
    return localDataSource.getLoopButtonState();
  }

  @override
  Future<void> setLoopButtonState(bool value) {
    return localDataSource.setLoopButtonState(value);
  }
}