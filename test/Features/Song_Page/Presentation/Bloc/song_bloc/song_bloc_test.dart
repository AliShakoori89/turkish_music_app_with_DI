import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Song_Page/Domain/repositories/song_repository.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/event.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/state.dart';

import 'package:ritim/Features/Song_Page/Domain/entities/song_entity.dart';
import 'package:ritim/Features/Song_Page/Domain/entities/song_details_entity.dart';

class FakeSongRepository implements SongRepository {
  final Map<String, Completer<List<SongEntity>>> responses = {};
  final Map<String, Completer<void>> started = {};

  void prepareSearch(String query) {
    responses[query] = Completer<List<SongEntity>>();
    started[query] = Completer<void>();
  }

  @override
  Future<List<SongEntity>> getAllSongs(String char) {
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
  Future<SongDetailsEntity> getSongByID(int id) async {
    return SongDetailsEntity(id: id);
  }
}

void main() {
  late FakeSongRepository repository;
  late SongBloc songBloc;

  setUp(() {
    repository = FakeSongRepository();
    songBloc = SongBloc(repository);
  });

  tearDown(() async {
    await songBloc.close();
  });

  group('SongBloc search', () {
    test('should clear previous search results', () async {
      repository.prepareSearch('first');

      final searchExpectation = expectLater(
        songBloc.stream,
        emitsThrough(
          isA<SongState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                SongStatus.success,
              )
              .having(
                (state) => state.allSongList.map((song) => song.id).toList(),
                'song ids',
                [10],
              ),
        ),
      );

      songBloc.add(FetchAllSongsEvent(char: 'first'));

      await repository.started['first']!.future;

      repository.responses['first']!.complete([
        SongEntity(id: 10, name: 'First Song'),
      ]);

      await searchExpectation;

      final clearExpectation = expectLater(
        songBloc.stream,
        emitsThrough(
          isA<SongState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                SongStatus.initial,
              )
              .having(
                (state) => state.allSongList,
                'allSongList',
                isEmpty,
              ),
        ),
      );

      songBloc.add(ClearSongSearchEvent());

      await clearExpectation;

      expect(songBloc.state.searchStatus, SongStatus.initial);
      expect(songBloc.state.allSongList, isEmpty);
    });

    test('should ignore older search response', () async {
      repository.prepareSearch('old');
      repository.prepareSearch('new');

      songBloc.add(FetchAllSongsEvent(char: 'old'));

      await repository.started['old']!.future;

      songBloc.add(FetchAllSongsEvent(char: 'new'));

      await repository.started['new']!.future;

      final newResultExpectation = expectLater(
        songBloc.stream,
        emitsThrough(
          isA<SongState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                SongStatus.success,
              )
              .having(
                (state) => state.allSongList.map((song) => song.id).toList(),
                'song ids',
                [20],
              ),
        ),
      );

      repository.responses['new']!.complete([
        SongEntity(id: 20, name: 'New Song'),
      ]);

      await newResultExpectation;

      // The older request responds after the newer request.
      repository.responses['old']!.complete([
        SongEntity(id: 10, name: 'Old Song'),
      ]);

      await Future<void>.delayed(Duration.zero);

      expect(songBloc.state.searchStatus, SongStatus.success);
      expect(
        songBloc.state.allSongList.map((song) => song.id).toList(),
        [20],
      );
    });

    test('should not restore results after clearing an active request',
        () async {
      repository.prepareSearch('pending');

      songBloc.add(FetchAllSongsEvent(char: 'pending'));

      await repository.started['pending']!.future;

      final clearExpectation = expectLater(
        songBloc.stream,
        emitsThrough(
          isA<SongState>()
              .having(
                (state) => state.searchStatus,
                'searchStatus',
                SongStatus.initial,
              )
              .having(
                (state) => state.allSongList,
                'allSongList',
                isEmpty,
              ),
        ),
      );

      songBloc.add(ClearSongSearchEvent());

      await clearExpectation;

      // Complete the request after the search has been cleared.
      repository.responses['pending']!.complete([
        SongEntity(id: 30, name: 'Pending Song'),
      ]);

      await Future<void>.delayed(Duration.zero);

      expect(songBloc.state.searchStatus, SongStatus.initial);
      expect(songBloc.state.allSongList, isEmpty);
    });
  });
}






