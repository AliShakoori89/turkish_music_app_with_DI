
import '../../Domain/entities/song_details_entity.dart';
import '../../Domain/entities/song_entity.dart';
import '../../Domain/repositories/song_repository.dart';
import '../dataSources/song_remote_data_source.dart';
import '../mappers/song_mapper.dart';

class SongRepositoryImpl implements SongRepository {
  final SongRemoteDataSource _remoteDataSource;

  SongRepositoryImpl({
    required SongRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<SongEntity>> getAllSongs(String char) async {
    final songs = await _remoteDataSource.getAllSongs(char);

    return songs.map(SongMapper.toEntity).toList();
  }

  @override
  Future<SongDetailsEntity> getSongByID(int id) async {
    final song = await _remoteDataSource.getSongByID(id);

    return SongMapper.toDetailsEntity(song);
  }
}
