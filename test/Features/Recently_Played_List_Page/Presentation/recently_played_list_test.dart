import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Recently_Played_List_Page/Domain/entities/recently_played_song_entity.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/get_recently_played_songs.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/recently_played_list.dart';

class FakeRecentlyPlaySongRepository
    implements RecentlyPlaySongRepository {
  final StreamController<void> controller =
      StreamController<void>.broadcast();

  Completer<List<RecentlyPlayedSongEntity>>? getCompleter;

  List<RecentlyPlayedSongEntity> songs = [];

  Object? getError;

  @override
  Stream<void> get updateStream => controller.stream;

  @override
  Future<List<RecentlyPlayedSongEntity>> getAllSongsRepo() {
    if (getError != null) {
      return Future.error(getError!);
    }

    if (getCompleter != null) {
      return getCompleter!.future;
    }

    return Future.value(songs);
  }

  @override
  Future<void> saveRecentlyPlayedSong(
    RecentlyPlayedSongEntity song,
  ) async {}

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

  Widget createApp() {
    return MaterialApp(
      home: Scaffold(
        body: BlocProvider.value(
          value: bloc,
          child: const RecentlyPlaylist(),
        ),
      ),
    );
  }

  group('RecentlyPlaylist', () {
    testWidgets('should display No Song when list is empty',
        (tester) async {
      repository.songs = [];

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('No Song'), findsOneWidget);
    });

    testWidgets('should display No Song when loading fails',
        (tester) async {
      repository.getError = Exception('Loading failed');

      await tester.pumpWidget(createApp());
      await tester.pumpAndSettle();

      expect(find.text('No Song'), findsOneWidget);
    });
  });
}






