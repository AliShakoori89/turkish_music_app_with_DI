
import 'dart:async';

import '../../Domain/repositories/mini_player_repository.dart';
import '../dataSources/mini_player_local_data_source.dart';
import '../models/mini_player_model.dart';

class MiniPlayerRepositoryImpl implements MiniPlayerRepository {
  MiniPlayerRepositoryImpl(this._dataSource);

  final MiniPlayerLocalDataSource _dataSource;

  final StreamController<bool> _miniPlayerController =
  StreamController<bool>.broadcast();

  MiniPlayerModel? _song;

  @override
  MiniPlayerModel? get song => _song;

  @override
  Stream<bool> getMiniPlayerStream() => _miniPlayerController.stream;

  @override
  Future<void> saveToMiniPlayer(MiniPlayerModel song) async {
    await _dataSource.saveSong(song);

    _song = song;
    _miniPlayerController.add(true);
  }

  @override
  Future<void> loadLastSong() async {
    final song = await _dataSource.loadSong();

    if (song == null) return;

    _song = song;
    _miniPlayerController.add(true);
  }
}
