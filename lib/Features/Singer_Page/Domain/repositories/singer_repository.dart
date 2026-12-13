import '../entities/singer_entity.dart';

abstract class SingerRepository {
  Future<List<SingerEntity>> getFamousSinger();

  Future<List<SingerEntity>> getAllSinger();

  Future<List<String>> getAllSingerName();
}
