import '../entities/song_entity.dart';
import '../entities/song_details_entity.dart';

abstract class SongRepository {
  Future<List<SongEntity>> getAllSongs(String char);

  Future<SongDetailsEntity> getSongByID(int id);
}
