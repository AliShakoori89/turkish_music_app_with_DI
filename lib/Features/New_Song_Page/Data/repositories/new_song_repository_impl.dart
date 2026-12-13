import '../../Domain/entities/new_song_entity.dart';
import '../../Domain/repositories/new_song_repository.dart';
import '../dataSources/new_song_remote_data_source.dart';
import '../models/new_song_model_mapper.dart';

class NewSongRepositoryImpl implements NewSongRepository {
  final NewSongRemoteDataSource _remoteDataSource;

  NewSongRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<NewSongEntity>> getNewMusic() async {
    try {
      final songs = await _remoteDataSource.getNewSongs();

      final startIndex = songs.length >= 4 ? songs.length - 4 : 0;

      return songs.sublist(startIndex).map((song) => song.toEntity()).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<NewSongEntity>> getAllNewMusic() async {
    try {
      final songs = await _remoteDataSource.getNewSongs();

      return songs.reversed.take(60).map((song) => song.toEntity()).toList();
    } catch (_) {
      return [];
    }
  }
}
