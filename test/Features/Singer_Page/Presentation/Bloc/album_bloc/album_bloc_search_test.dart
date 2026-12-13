import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import 'package:ritim/Features/Singer_Page/Domain/repositories/album_repository.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_singer_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_album_all_songs.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/state.dart';

class FakeAsyncAlbumRepository implements AlbumRepository {
  final Map<String, Completer<List<AlbumDataModel>>> responses = {};
  final Map<String, Completer<void>> started = {};

  void prepareSearch(String query) {
    responses[query] = Completer<List<AlbumDataModel>>();
    started[query] = Completer<void>();
  }

  @override
  Future<List<AlbumDataModel>> getAllAlbum(String char) {
    final startedCompleter = started[char];

    if (startedCompleter != null && !startedCompleter.isCompleted) {
      startedCompleter.complete();
    }

    final response = responses[char];

    if (response == null) {
      throw StateError('No response prepared for query: $char');
    }

    return response.future;
  }

  @override
  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    return [];
  }

  @override
  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(int albumID) async {
    return [];
  }
}

void main() {
  late FakeAsyncAlbumRepository repository;
  late AlbumBloc albumBloc;

  setUp(() {
    repository = FakeAsyncAlbumRepository();

    albumBloc = AlbumBloc(
      getAllAlbums: GetAllAlbums(repository),
      getSingerAllAlbums: GetSingerAllAlbums(repository),
      getAlbumAllSongs: GetAlbumAllSongs(repository),
    );
  });

  tearDown(() async {
    await albumBloc.close();
  });

  group('AlbumBloc search', () {
    test('should clear previous search results', () async {
      repository.prepareSearch('first');

      final searchExpectation = expectLater(
        albumBloc.stream,
        emitsThrough(
          isA<AlbumState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                AlbumStatus.success,
              )
              .having(
                (state) => state.allAlbum.map((album) => album.id).toList(),
                'album ids',
                [10],
              ),
        ),
      );

      albumBloc.add(GetAllAlbumEvent(char: 'first'));

      await repository.started['first']!.future;

      repository.responses['first']!.complete([
        AlbumDataModel(id: 10, name: 'First Album'),
      ]);

      await searchExpectation;

      final clearExpectation = expectLater(
        albumBloc.stream,
        emitsThrough(
          isA<AlbumState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                AlbumStatus.initial,
              )
              .having(
                (state) => state.allAlbum,
                'allAlbum',
                isEmpty,
              ),
        ),
      );

      albumBloc.add(ClearAlbumSearchEvent());

      await clearExpectation;

      expect(albumBloc.state.searchStatus, AlbumStatus.initial);
      expect(albumBloc.state.allAlbum, isEmpty);
    });

    test('should ignore older search response', () async {
      repository.prepareSearch('old');
      repository.prepareSearch('new');

      albumBloc.add(GetAllAlbumEvent(char: 'old'));

      await repository.started['old']!.future;

      albumBloc.add(GetAllAlbumEvent(char: 'new'));

      await repository.started['new']!.future;

      final newResultExpectation = expectLater(
        albumBloc.stream,
        emitsThrough(
          isA<AlbumState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                AlbumStatus.success,
              )
              .having(
                (state) => state.allAlbum.map((album) => album.id).toList(),
                'album ids',
                [20],
              ),
        ),
      );

      repository.responses['new']!.complete([
        AlbumDataModel(id: 20, name: 'New Album'),
      ]);

      await newResultExpectation;

      repository.responses['old']!.complete([
        AlbumDataModel(id: 10, name: 'Old Album'),
      ]);

      await Future<void>.delayed(Duration.zero);

      expect(albumBloc.state.searchStatus, AlbumStatus.success);
      expect(
        albumBloc.state.allAlbum.map((album) => album.id).toList(),
        [20],
      );
    });

    test('should not restore results after clearing an active request',
        () async {
      repository.prepareSearch('pending');

      albumBloc.add(GetAllAlbumEvent(char: 'pending'));

      await repository.started['pending']!.future;

      final clearExpectation = expectLater(
        albumBloc.stream,
        emitsThrough(
          isA<AlbumState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                AlbumStatus.initial,
              )
              .having(
                (state) => state.allAlbum,
                'allAlbum',
                isEmpty,
              ),
        ),
      );

      albumBloc.add(ClearAlbumSearchEvent());

      await clearExpectation;

      repository.responses['pending']!.complete([
        AlbumDataModel(id: 30, name: 'Pending Album'),
      ]);

      await Future<void>.delayed(Duration.zero);

      expect(albumBloc.state.searchStatus, AlbumStatus.initial);
      expect(albumBloc.state.allAlbum, isEmpty);
    });
  });
}
