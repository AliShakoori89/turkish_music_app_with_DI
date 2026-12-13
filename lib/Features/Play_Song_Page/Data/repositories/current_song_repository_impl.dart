import '../../Domain/entities/current_song_entity.dart';
import '../../Domain/repositories/current_song_repository.dart';
import '../dataSources/current_song_local_data_source.dart';

class CurrentSongRepositoryImpl implements CurrentSongRepository {
  final CurrentSongLocalDataSource localDataSource;

  CurrentSongRepositoryImpl(this.localDataSource);

  @override
  Future<void> saveCurrentSong(CurrentSongEntity currentSong) {
    return localDataSource.saveCurrentSong(
      songId: currentSong.songId,
      albumId: currentSong.albumId,
    );
  }
}