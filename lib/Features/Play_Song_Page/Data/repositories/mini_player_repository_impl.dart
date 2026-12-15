
import 'dart:async';
import '../../Domain/entities/mini_player_entity.dart';
import '../../Domain/repositories/mini_player_repository.dart';
import '../dataSources/mini_player_local_data_source.dart';
import '../mappers/mini_player_mapper.dart';

class MiniPlayerRepositoryImpl implements MiniPlayerRepository {
  MiniPlayerRepositoryImpl(this._dataSource);

  final MiniPlayerLocalDataSource _dataSource;

  final StreamController<bool> _miniPlayerController =
  StreamController<bool>.broadcast();

  MiniPlayerEntity? _song;

  @override
  MiniPlayerEntity? get song => _song;

  @override
  Stream<bool> getMiniPlayerStream() => _miniPlayerController.stream;

  @override
  Future<void> saveToMiniPlayer(MiniPlayerEntity song) async {

    final model = MiniPlayerMapper.toModel(song);

    await _dataSource.saveSong(model);

    _song = song;
    _miniPlayerController.add(true);
  }

  @override
  Future<void> loadLastSong() async {
    final model  = await _dataSource.loadSong();

    if (model  == null) return;

    _song = MiniPlayerMapper.toEntity(model);
    _miniPlayerController.add(true);
  }
}
