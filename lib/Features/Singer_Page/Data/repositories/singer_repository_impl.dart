
import '../../Domain/entities/singer_entity.dart';
import '../../Domain/repositories/singer_repository.dart';
import '../dataSources/singer_remote_data_source.dart';
import '../mappers/singer_mapper.dart';

class SingerRepositoryImpl implements SingerRepository {
  final SingerRemoteDataSource _remoteDataSource;

  SingerRepositoryImpl({
    required SingerRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<SingerEntity>> getFamousSinger() async {
    try {
      final singerModel = await _remoteDataSource.getAllSingers();

      return singerModel.data
          .where((singer) => singer.isBest == true)
          .toList()
          .reversed
          .map(SingerMapper.toEntity)
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<SingerEntity>> getAllSinger() async {
    try {
      final singerModel = await _remoteDataSource.getAllSingers();

      return singerModel.data.map(SingerMapper.toEntity).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<String>> getAllSingerName() async {
    try {
      final singerModel = await _remoteDataSource.getAllSingers();

      return singerModel.data.map((singer) => singer.name ?? '').toList();
    } catch (e) {
      return [];
    }
  }
}
