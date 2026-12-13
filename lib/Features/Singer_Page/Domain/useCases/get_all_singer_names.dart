import '../repositories/singer_repository.dart';

class GetAllSingerNames {
  final SingerRepository repository;

  GetAllSingerNames(this.repository);

  Future<List<String>> call() {
    return repository.getAllSingerName();
  }
}
