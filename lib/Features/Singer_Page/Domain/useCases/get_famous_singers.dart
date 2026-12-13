import '../entities/singer_entity.dart';
import '../repositories/singer_repository.dart';

class GetFamousSingers {
  final SingerRepository repository;

  GetFamousSingers(this.repository);

  Future<List<SingerEntity>> call() {
    return repository.getFamousSinger();
  }
}
