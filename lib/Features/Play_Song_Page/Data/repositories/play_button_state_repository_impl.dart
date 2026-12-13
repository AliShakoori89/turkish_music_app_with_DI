import 'package:ritim/Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';

class PlayButtonStateRepositoryImpl
    implements PlayButtonStateRepository {
  final ButtonStateLocalDataSource localDataSource;

  PlayButtonStateRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<bool> getPlayButtonState() {
    return localDataSource.getPlayButtonState();
  }

  @override
  Future<void> setPlayButtonState(bool value) {
    return localDataSource.setPlayButtonState(value);
  }
}