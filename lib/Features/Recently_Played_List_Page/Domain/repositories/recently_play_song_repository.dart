import 'dart:async';
import '../entities/recently_played_song_entity.dart';

abstract class RecentlyPlaySongRepository {
  Stream<void> get updateStream;

  Future<List<RecentlyPlayedSongEntity>> getAllSongsRepo();

  Future<void> saveRecentlyPlayedSong(RecentlyPlayedSongEntity song);
}
