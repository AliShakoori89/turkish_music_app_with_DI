import 'dart:async';

import '../../Domain/entities/recently_played_song_entity.dart';
import '../../Domain/repositories/recently_play_song_repository.dart';
import '../dataSources/recently_played_local_data_source.dart';
import '../models/recently_played_song_mapper.dart';

class RecentlyPlaySongRepositoryImpl
    implements RecentlyPlaySongRepository {
  RecentlyPlaySongRepositoryImpl({
    required RecentlyPlayedLocalDataSource dataSource,
  }) : _dataSource = dataSource;

  final RecentlyPlayedLocalDataSource _dataSource;

  final StreamController<void> _updateController =
      StreamController<void>.broadcast();

  @override
  Stream<void> get updateStream => _updateController.stream;

  @override
  Future<List<RecentlyPlayedSongEntity>> getAllSongsRepo() async {
    final songs = await _dataSource.getAllRecentlyPlayedSongs();

    return songs
        .map(RecentlyPlayedSongMapper.fromSaveSongModel)
        .toList();
  }

  @override
  Future<void> saveRecentlyPlayedSong(
    RecentlyPlayedSongEntity song,
  ) async {
    if (song.singerName != null && song.fileSource != null) {
      await _dataSource.saveRecentlyPlayedSong(
        RecentlyPlayedSongMapper.toSaveSongModel(song),
      );

      _updateController.add(null);
    }
  }

  Future<void> dispose() async {
    await _updateController.close();
  }
}
