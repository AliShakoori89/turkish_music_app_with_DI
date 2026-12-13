import '../entities/new_song_entity.dart';

abstract class NewSongRepository {
  Future<List<NewSongEntity>> getNewMusic();

  Future<List<NewSongEntity>> getAllNewMusic();
}
