import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/get_recently_played_songs.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/event.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/state.dart';

class FakeRecentlyPlaySongRepository
    implements RecentlyPlaySongRepository {
  final StreamController<void> controller =
      StreamController<void>.broadcast();

  List<RecentlyPlayedSongEntity> songs = [];

  RecentlyPlayedSongEntity? savedSong;

  bool shouldThrowOnGet = false;
  bool shouldThrowOnSave = false;

  @override
  Stream<void> get updateStream => controller.stream;

  @override
  Future<List<RecentlyPlayedSongEntity>> getAllSongsRepo() async {
    if (shouldThrowOnGet) {
      throw Exception('Get songs failed');
    }
    return songs;
  }

  @override
  Future<void> saveRecentlyPlayedSong(
    RecentlyPlayedSongEntity song,
  ) async {
    if (shouldThrowOnSave) {
      throw Exception('Save song failed');
    }
    savedSong = song;
  }

  Future<void> dispose() => controller.close();
}

void main() {
  late FakeRecentlyPlaySongRepository repository;
  late RecentlyPlaySongBloc bloc;

  setUp(() {
    repository = FakeRecentlyPlaySongRepository();

    bloc = RecentlyPlaySongBloc(
      recentlyPlaySongRepository: repository,
      getRecentlyPlayedSongs: GetRecentlyPlayedSongs(repository),
      saveRecentlyPlayedSong: SaveRecentlyPlayedSong(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
    await repository.dispose();
  });

  group('RecentlyPlaySongBloc', () {
    test('should have initial state', () {
      expect(
        bloc.state,
        RecentlyPlaySongState.initial(),
      );
    });

    test('should emit loading and success when songs are loaded',
        () async {
      repository.songs = const [
        RecentlyPlayedSongEntity(
          id: 1,
          name: 'Song One',
          singerName: 'Singer One',
          fileSource: '/audio/one.mp3',
        ),
      ];

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RecentlyPlaySongState>()
              .having(
                (state) => state.status,
                'status',
                RecentlyPlaySongStatus.loading,
              ),
          isA<RecentlyPlaySongState>()
              .having(
                (state) => state.status,
                'status',
                RecentlyPlaySongStatus.success,
              )
              .having(
                (state) => state.allRecentlySongs,
                'allRecentlySongs',
                repository.songs,
              ),
        ]),
      );

      bloc.add(GetAllPlayedSongsEvent());

      await expectation;
    });

    test('should emit loading and error when loading fails', () async {
      repository.shouldThrowOnGet = true;

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.loading,
          ),
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.error,
          ),
        ]),
      );

      bloc.add(GetAllPlayedSongsEvent());

      await expectation;
    });

    test('should emit loading and success when song is saved',
        () async {
      const song = RecentlyPlayedSongEntity(
        id: 10,
        name: 'Test Song',
        singerName: 'Test Singer',
        fileSource: '/audio/test.mp3',
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.loading,
          ),
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.success,
          ),
        ]),
      );

      bloc.add(
        SavePlayedSongIDToRecentlyPlayedEvent(
          recentlyPlayedSongIdModel: song,
        ),
      );

      await expectation;

      expect(repository.savedSong, song);
    });

    test('should emit loading and error when saving fails', () async {
      repository.shouldThrowOnSave = true;

      const song = RecentlyPlayedSongEntity(
        id: 10,
        name: 'Test Song',
        singerName: 'Test Singer',
        fileSource: '/audio/test.mp3',
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.loading,
          ),
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.error,
          ),
        ]),
      );

      bloc.add(
        SavePlayedSongIDToRecentlyPlayedEvent(
          recentlyPlayedSongIdModel: song,
        ),
      );

      await expectation;
    });

    test('should reload songs when repository update stream emits',
        () async {
      repository.songs = const [
        RecentlyPlayedSongEntity(
          id: 20,
          name: 'Updated Song',
          singerName: 'Updated Singer',
          fileSource: '/audio/updated.mp3',
        ),
      ];

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RecentlyPlaySongState>().having(
            (state) => state.status,
            'status',
            RecentlyPlaySongStatus.loading,
          ),
          isA<RecentlyPlaySongState>()
              .having(
                (state) => state.status,
                'status',
                RecentlyPlaySongStatus.success,
              )
              .having(
                (state) => state.allRecentlySongs,
                'allRecentlySongs',
                repository.songs,
              ),
        ]),
      );

      repository.controller.add(null);

      await expectation;
    });
  });
}
