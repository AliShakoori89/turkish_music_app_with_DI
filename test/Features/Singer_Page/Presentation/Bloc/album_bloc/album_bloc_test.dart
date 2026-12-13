import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import 'package:ritim/Features/Singer_Page/Domain/repositories/album_repository.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_singer_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_album_all_songs.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/state.dart';

import 'package:ritim/Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import 'package:ritim/Features/Play_Song_Page/Data/repositories/play_button_state_repository_impl.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/get_play_button_state.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/set_play_button_state.dart';

class FakeAlbumRepository implements AlbumRepository {
  bool shouldFail = false;

  final albums = <AlbumDataModel>[
    AlbumDataModel(id: 1, name: 'Album 1'),
    AlbumDataModel(id: 2, name: 'Album 2'),
  ];

  final songs = <AlbumDataMusicModel>[
    AlbumDataMusicModel(id: 10, name: 'Song 1'),
    AlbumDataMusicModel(id: 11, name: 'Song 2'),
  ];

  @override
  Future<List<AlbumDataModel>> getAllAlbum(String char) async {
    if (shouldFail) throw Exception('Failed to get albums');
    return albums;
  }

  @override
  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    if (shouldFail) throw Exception('Failed to get singer albums');
    return albums;
  }

  @override
  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(int albumID) async {
    if (shouldFail) throw Exception('Failed to get album songs');
    return songs;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAlbumRepository repository;
  late AlbumBloc albumBloc;
  late PlayButtonStateBloc playButtonBloc;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'playButtonState': true,
    });

    repository = FakeAlbumRepository();

    final playButtonRepository = PlayButtonStateRepositoryImpl(
      localDataSource: ButtonStateLocalDataSource(),
    );

    playButtonBloc = PlayButtonStateBloc(
      getPlayButtonState: GetPlayButtonState(playButtonRepository),
      setPlayButtonState: SetPlayButtonState(playButtonRepository),
    );

    albumBloc = AlbumBloc(
      getAllAlbums: GetAllAlbums(repository),
      getSingerAllAlbums: GetSingerAllAlbums(repository),
      getAlbumAllSongs: GetAlbumAllSongs(repository),
    );
  });

  tearDown(() async {
    await albumBloc.close();
    await playButtonBloc.close();
  });

  group('AlbumBloc', () {
    test('initial state should be correct', () {
      expect(albumBloc.state.status, AlbumStatus.initial);
      expect(albumBloc.state.allAlbum, isEmpty);
      expect(albumBloc.state.singerAllAlbum, isEmpty);
      expect(albumBloc.state.albumAllSongs, isEmpty);
      expect(albumBloc.state.albumLength, 0);
    });

    test('should emit loading and success when getting all albums', () async {
      final expectation = expectLater(
        albumBloc.stream,
        emitsInOrder([
          isA<AlbumState>().having(
            (state) => state.searchStatus,
            'searchStatus',
            AlbumStatus.loading,
          ),
          isA<AlbumState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                AlbumStatus.success,
              )
              .having(
                (state) => state.allAlbum,
                'allAlbum',
                repository.albums,
              ),
        ]),
      );

      albumBloc.add(GetAllAlbumEvent(char: 'A'));

      await expectation;
    });

    test('should emit loading and success when getting singer albums',
        () async {
      final expectation = expectLater(
        albumBloc.stream,
        emitsInOrder([
          isA<AlbumState>().having(
            (state) => state.status,
            'status',
            AlbumStatus.loading,
          ),
          isA<AlbumState>()
              .having(
                (state) => state.status,
                'status',
                AlbumStatus.success,
              )
              .having(
                (state) => state.singerAllAlbum,
                'singerAllAlbum',
                repository.albums,
              ),
        ]),
      );

      albumBloc.add(GetSingerAllAlbumEvent(id: 25));

      await expectation;
    });

    test('should emit loading and error when getting all albums fails',
        () async {
      repository.shouldFail = true;

      final expectation = expectLater(
        albumBloc.stream,
        emitsInOrder([
          isA<AlbumState>().having(
            (state) => state.searchStatus,
            'searchStatus',
            AlbumStatus.loading,
          ),
          isA<AlbumState>().having(
            (state) => state.searchStatus,
            'searchStatus',
            AlbumStatus.error,
          ),
        ]),
      );

      albumBloc.add(GetAllAlbumEvent(char: 'A'));

      await expectation;
    });

    test('should emit loading and error when getting singer albums fails',
        () async {
      repository.shouldFail = true;

      final expectation = expectLater(
        albumBloc.stream,
        emitsInOrder([
          isA<AlbumState>().having(
            (state) => state.status,
            'status',
            AlbumStatus.loading,
          ),
          isA<AlbumState>().having(
            (state) => state.status,
            'status',
            AlbumStatus.error,
          ),
        ]),
      );

      albumBloc.add(GetSingerAllAlbumEvent(id: 25));

      await expectation;
    });

    test('should emit loading and success when getting album songs', () async {
      final playButtonExpectation = expectLater(
        playButtonBloc.stream,
        emitsInOrder([
          isA<PlayButtonState>().having(
            (state) => state.status,
            'status',
            PlayButtonStatus.loading,
          ),
          isA<PlayButtonState>()
              .having(
                (state) => state.status,
                'status',
                PlayButtonStatus.success,
              )
              .having(
                (state) => state.playButtonState,
                'playButtonState',
                true,
              ),
        ]),
      );

      final albumExpectation = expectLater(
        albumBloc.stream,
        emitsInOrder([
          isA<AlbumState>().having(
            (state) => state.status,
            'status',
            AlbumStatus.loading,
          ),
          isA<AlbumState>()
              .having(
                (state) => state.status,
                'status',
                AlbumStatus.success,
              )
              .having(
                (state) => state.albumAllSongs,
                'albumAllSongs',
                repository.songs,
              ),
        ]),
      );

      albumBloc.add(
        GetAlbumAllSongsEvent(
          albumId: 100,
          playButtonStateBloc: playButtonBloc,
        ),
      );

      await albumExpectation;
      await playButtonExpectation;
    });

    test('should emit loading and error when getting album songs fails',
        () async {
      repository.shouldFail = true;

      final expectation = expectLater(
        albumBloc.stream,
        emitsInOrder([
          isA<AlbumState>().having(
            (state) => state.status,
            'status',
            AlbumStatus.loading,
          ),
          isA<AlbumState>().having(
            (state) => state.status,
            'status',
            AlbumStatus.error,
          ),
        ]),
      );

      albumBloc.add(
        GetAlbumAllSongsEvent(
          albumId: 100,
          playButtonStateBloc: playButtonBloc,
        ),
      );

      await expectation;
    });

    test('should reset state when ResetAlbumStateEvent is added', () async {
      final expectation = expectLater(
        albumBloc.stream,
        emits(
          isA<AlbumState>()
              .having(
                (state) => state.status,
                'status',
                AlbumStatus.initial,
              )
              .having(
                (state) => state.allAlbum,
                'allAlbum',
                isEmpty,
              ),
        ),
      );

      albumBloc.add(ResetAlbumStateEvent());

      await expectation;
    });
  });
}


