import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Playlist_Page/Domain/entities/playlist_song_entity.dart';
import 'package:ritim/Features/Playlist_Page/Domain/repositories/play_list_repository.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/add_music_id_to_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/add_to_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/get_music_from_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/is_music_in_playlist.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/remove_from_play_list.dart';
import 'package:ritim/Features/Playlist_Page/Domain/useCases/remove_music_id_from_list.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/state.dart';

class FakePlayListRepository implements PlayListRepository {
  final Set<String> failures = {};

  bool addResult = true;
  bool removeResult = true;
  bool favoriteResult = false;

  int? addedMusicId;
  int? removedMusicId;
  int? savedMusicId;
  int? deletedMusicId;
  int? checkedMusicId;

  int getMusicCallCount = 0;

  List<PlaylistSongEntity> musicList = [];

  void _throwIfNeeded(String method) {
    if (failures.contains(method)) {
      throw Exception('$method failed');
    }
  }

  @override
  Future<bool> addToPlayList(int musicID) async {
    _throwIfNeeded('addToPlayList');
    addedMusicId = musicID;
    return addResult;
  }

  @override
  Future<bool> removeFromPlayList(int musicID) async {
    _throwIfNeeded('removeFromPlayList');
    removedMusicId = musicID;
    return removeResult;
  }

  @override
  Future<List<PlaylistSongEntity>> getMusicFromPlayList() async {
    _throwIfNeeded('getMusicFromPlayList');
    getMusicCallCount++;
    return musicList;
  }

  @override
  Future<void> addMusicIDToList(int id) async {
    _throwIfNeeded('addMusicIDToList');
    savedMusicId = id;
  }

  @override
  Future<void> removeMusicIDFromList(int id) async {
    _throwIfNeeded('removeMusicIDFromList');
    deletedMusicId = id;
  }

  @override
  Future<bool> isMusicInPlaylist(int id) async {
    _throwIfNeeded('isMusicInPlaylist');
    checkedMusicId = id;
    return favoriteResult;
  }
}

void main() {
  late FakePlayListRepository repository;
  late PlaylistBloc bloc;

  PlaylistBloc createBloc() {
    return PlaylistBloc(
      addToPlayList: AddToPlayList(repository),
      removeFromPlayList: RemoveFromPlayList(repository),
      getMusicFromPlayList: GetMusicFromPlayList(repository),
      addMusicIDToList: AddMusicIDToList(repository),
      removeMusicIDFromList: RemoveMusicIDFromList(repository),
      isMusicInPlaylist: IsMusicInPlaylist(repository),
    );
  }

  Future<PlaylistState> dispatch(PlayListEvent event) async {
    final stateFuture = bloc.stream.first;
    bloc.add(event);
    return stateFuture;
  }

  setUp(() {
    repository = FakePlayListRepository();
    bloc = createBloc();
  });

  tearDown(() async {
    await bloc.close();
  });

  group('PlaylistBloc initial state', () {
    test('should have correct initial state', () {
      expect(bloc.state.status, PlayListStatus.initial);
      expect(bloc.state.playlistSongs, isEmpty);
      expect(bloc.state.isFavorite, isFalse);
    });
  });

  group('AddMusicToPlaylistEvent', () {
    test('should add music and emit success state', () async {
      repository.favoriteResult = true;
      repository.musicList = [
        PlaylistSongEntity(id: 1, name: 'Song One'),
      ];

      final state = await dispatch(
        AddMusicToPlaylistEvent(songID: 10),
      );

      expect(repository.addedMusicId, 10);
      expect(repository.savedMusicId, 10);
      expect(repository.getMusicCallCount, 1);
      expect(repository.checkedMusicId, 10);

      expect(state.status, PlayListStatus.success);
      expect(state.playlistSongs, hasLength(1));
      expect(state.playlistSongs.first.name, 'Song One');
      expect(state.isFavorite, isTrue);
    });

    test('should emit error when adding remote music throws', () async {
      repository.failures.add('addToPlayList');

      final state = await dispatch(
        AddMusicToPlaylistEvent(songID: 10),
      );

      expect(state.status, PlayListStatus.error);
    });

    test('should emit error when saving local music ID throws', () async {
      repository.failures.add('addMusicIDToList');

      final state = await dispatch(
        AddMusicToPlaylistEvent(songID: 10),
      );

      expect(state.status, PlayListStatus.error);
    });

    test('should emit error when getting playlist throws', () async {
      repository.failures.add('getMusicFromPlayList');

      final state = await dispatch(
        AddMusicToPlaylistEvent(songID: 10),
      );

      expect(state.status, PlayListStatus.error);
    });

    test('should emit error when checking favorite throws', () async {
      repository.failures.add('isMusicInPlaylist');

      final state = await dispatch(
        AddMusicToPlaylistEvent(songID: 10),
      );

      expect(state.status, PlayListStatus.error);
    });

    test('should emit success even when remote add returns false', () async {
      repository.addResult = false;

      final state = await dispatch(
        AddMusicToPlaylistEvent(songID: 10),
      );

      expect(state.status, PlayListStatus.success);
      expect(repository.savedMusicId, 10);
    });
  });

  group('RemoveMusicFromPlaylistEvent', () {
    test('should remove music and emit success state', () async {
      repository.favoriteResult = false;
      repository.musicList = [
        PlaylistSongEntity(id: 2, name: 'Song Two'),
      ];

      final state = await dispatch(
        RemoveMusicFromPlaylistEvent(songID: 20),
      );

      expect(repository.removedMusicId, 20);
      expect(repository.deletedMusicId, 20);
      expect(repository.getMusicCallCount, 1);
      expect(repository.checkedMusicId, 20);

      expect(state.status, PlayListStatus.success);
      expect(state.playlistSongs, hasLength(1));
      expect(state.isFavorite, isFalse);
    });

    test('should emit error when remote remove throws', () async {
      repository.failures.add('removeFromPlayList');

      final state = await dispatch(
        RemoveMusicFromPlaylistEvent(songID: 20),
      );

      expect(state.status, PlayListStatus.error);
    });

    test('should emit error when removing local music ID throws', () async {
      repository.failures.add('removeMusicIDFromList');

      final state = await dispatch(
        RemoveMusicFromPlaylistEvent(songID: 20),
      );

      expect(state.status, PlayListStatus.error);
    });

    test('should emit success even when remote remove returns false', () async {
      repository.removeResult = false;

      final state = await dispatch(
        RemoveMusicFromPlaylistEvent(songID: 20),
      );

      expect(state.status, PlayListStatus.success);
      expect(repository.deletedMusicId, 20);
    });
  });

  group('GetAllMusicInPlaylistEvent', () {
    test('should load playlist songs', () async {
      repository.musicList = [
        PlaylistSongEntity(id: 1, name: 'Song One'),
        PlaylistSongEntity(id: 2, name: 'Song Two'),
      ];

      final state = await dispatch(GetAllMusicInPlaylistEvent());

      expect(repository.getMusicCallCount, 1);
      expect(state.status, PlayListStatus.success);
      expect(state.playlistSongs, hasLength(2));
    });

    test('should emit error when loading playlist fails', () async {
      repository.failures.add('getMusicFromPlayList');

      final state = await dispatch(GetAllMusicInPlaylistEvent());

      expect(state.status, PlayListStatus.error);
    });
  });

  group('SaveSongIDEvent', () {
    test('should save song ID and update favorite state', () async {
      repository.favoriteResult = true;

      final state = await dispatch(
        SaveSongIDEvent(songID: 30),
      );

      expect(repository.savedMusicId, 30);
      expect(repository.checkedMusicId, 30);
      expect(state.status, PlayListStatus.success);
      expect(state.isFavorite, isTrue);
    });

    test('should emit error when saving song ID fails', () async {
      repository.failures.add('addMusicIDToList');

      final state = await dispatch(
        SaveSongIDEvent(songID: 30),
      );

      expect(state.status, PlayListStatus.error);
    });
  });

  group('RemoveSongIDEvent', () {
    test('should remove song ID and update favorite state', () async {
      repository.favoriteResult = false;

      final state = await dispatch(
        RemoveSongIDEvent(songID: 40),
      );

      expect(repository.deletedMusicId, 40);
      expect(repository.checkedMusicId, 40);
      expect(state.status, PlayListStatus.success);
      expect(state.isFavorite, isFalse);
    });

    test('should emit error when removing song ID fails', () async {
      repository.failures.add('removeMusicIDFromList');

      final state = await dispatch(
        RemoveSongIDEvent(songID: 40),
      );

      expect(state.status, PlayListStatus.error);
    });
  });

  group('SearchSongIDEvent', () {
    test('should emit success when song is favorite', () async {
      repository.favoriteResult = true;

      final state = await dispatch(
        SearchSongIDEvent(songID: 50),
      );

      expect(repository.checkedMusicId, 50);
      expect(state.status, PlayListStatus.success);
      expect(state.isFavorite, isTrue);
    });

    test('should emit success when song is not favorite', () async {
      repository.favoriteResult = false;

      final state = await dispatch(
        SearchSongIDEvent(songID: 50),
      );

      expect(state.status, PlayListStatus.success);
      expect(state.isFavorite, isFalse);
    });

    test('should emit error when checking favorite fails', () async {
      repository.failures.add('isMusicInPlaylist');

      final state = await dispatch(
        SearchSongIDEvent(songID: 50),
      );

      expect(state.status, PlayListStatus.error);
    });
  });
}

