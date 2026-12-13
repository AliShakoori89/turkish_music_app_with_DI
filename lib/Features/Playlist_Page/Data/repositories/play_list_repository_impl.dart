import 'package:dio/dio.dart';

import 'package:ritim/Features/Playlist_Page/Data/dataSources/playlist_remote_data_source.dart';
import 'package:ritim/Features/Playlist_Page/Data/mappers/playlist_song_mapper.dart';
import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';
import 'package:ritim/Features/Playlist_Page/Domain/repositories/play_list_repository.dart';

class PlayListRepositoryImpl implements PlayListRepository {
  final PlaylistRemoteDataSource _remoteDataSource;

  PlayListRepositoryImpl({
    PlaylistRemoteDataSource? dataSource,
    Dio? dio,
  }) : _remoteDataSource =
            dataSource ?? PlaylistRemoteDataSource(dio: dio);

  @override
  Future<bool> addToPlayList(int musicID) {
    return _remoteDataSource.addToPlayList(musicID);
  }

  @override
  Future<bool> removeFromPlayList(int musicID) {
    return _remoteDataSource.removeFromPlayList(musicID);
  }

  @override
  Future<List<PlaylistSongEntity>> getMusicFromPlayList() async {
    final models = await _remoteDataSource.getMusicFromPlayList();

    return models.map(PlaylistSongMapper.toEntity).toList();
  }

  Future<String?> getAccessTokenValue() {
    return _remoteDataSource.getAccessTokenValue();
  }

  @override
  Future<void> addMusicIDToList(int id) {
    return _remoteDataSource.addMusicIDToList(id);
  }

  @override
  Future<void> removeMusicIDFromList(int id) {
    return _remoteDataSource.removeMusicIDFromList(id);
  }

  @override
  Future<bool> isMusicInPlaylist(int id) {
    return _remoteDataSource.isMusicInPlaylist(id);
  }
}
