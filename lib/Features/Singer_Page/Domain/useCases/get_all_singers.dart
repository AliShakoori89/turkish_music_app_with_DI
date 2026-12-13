import '../entities/singer_entity.dart';
import '../repositories/singer_repository.dart';

class GetAllSingers {
  final SingerRepository repository;

  GetAllSingers(this.repository);

  Future<List<SingerEntity>> call() {
    return repository.getAllSinger();
  }
}
