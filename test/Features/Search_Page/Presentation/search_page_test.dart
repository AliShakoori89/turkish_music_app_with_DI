
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Features/Search_Page/Presentation/search_page.dart';

import 'package:ritim/Features/Song_Page/Domain/repositories/song_repository.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/state.dart';

import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import 'package:ritim/Features/Singer_Page/Domain/repositories/album_repository.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_singer_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_album_all_songs.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/state.dart';

import 'package:ritim/Features/Song_Page/Domain/entities/song_entity.dart';
import 'package:ritim/Features/Song_Page/Domain/entities/song_details_entity.dart';

class FakeSongRepository implements SongRepository {
  final List<String> searchQueries = [];

  @override
  Future<List<SongEntity>> getAllSongs(String char) async {
    searchQueries.add(char);
    return [];
  }

  @override
  Future<SongDetailsEntity> getSongByID(int id) async {
    return const SongDetailsEntity();
  }
}

class FakeAlbumRepository implements AlbumRepository {
  final List<String> searchQueries = [];

  @override
  Future<List<AlbumDataModel>> getAllAlbum(String char) async {
    searchQueries.add(char);
    return [];
  }

  @override
  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    return [];
  }

  @override
  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(
      int albumID,
      ) async {
    return [];
  }
}

Future<void> pumpSearchPage(
    WidgetTester tester,
    SongBloc songBloc,
    AlbumBloc albumBloc,
    ) async {
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<SongBloc>.value(value: songBloc),
        BlocProvider<AlbumBloc>.value(value: albumBloc),
      ],
      child: const MaterialApp(
        home: SearchPage(),
      ),
    ),
  );

  await tester.pump();
}

void main() {
  group('SearchPage', () {
    late FakeSongRepository songRepository;
    late FakeAlbumRepository albumRepository;
    late SongBloc songBloc;
    late AlbumBloc albumBloc;

    setUp(() {
      songRepository = FakeSongRepository();
      albumRepository = FakeAlbumRepository();

      songBloc = SongBloc(songRepository);

      albumBloc = AlbumBloc(
        getAllAlbums: GetAllAlbums(albumRepository),
        getSingerAllAlbums: GetSingerAllAlbums(albumRepository),
        getAlbumAllSongs: GetAlbumAllSongs(albumRepository),
      );
    });

    tearDown(() async {
      await songBloc.close();
      await albumBloc.close();
    });

    testWidgets(
      'should search songs and albums after debounce delay',
          (tester) async {
        await pumpSearchPage(tester, songBloc, albumBloc);

        await tester.enterText(
          find.byType(TextField),
          'music',
        );

        await tester.pump(const Duration(milliseconds: 599));

        expect(songRepository.searchQueries, isEmpty);
        expect(albumRepository.searchQueries, isEmpty);

        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        await tester.pump();

        expect(songRepository.searchQueries, ['music']);
        expect(albumRepository.searchQueries, ['music']);
      },
    );

    testWidgets(
      'should execute only the latest search query',
          (tester) async {
        await pumpSearchPage(tester, songBloc, albumBloc);

        await tester.enterText(
          find.byType(TextField),
          'mu',
        );

        await tester.pump(const Duration(milliseconds: 300));

        await tester.enterText(
          find.byType(TextField),
          'music',
        );

        await tester.pump(const Duration(milliseconds: 599));

        expect(songRepository.searchQueries, isEmpty);
        expect(albumRepository.searchQueries, isEmpty);

        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        await tester.pump();

        expect(songRepository.searchQueries, ['music']);
        expect(albumRepository.searchQueries, ['music']);
      },
    );

    testWidgets(
      'should cancel pending search when query becomes shorter than two characters',
          (tester) async {
        await pumpSearchPage(tester, songBloc, albumBloc);

        await tester.enterText(
          find.byType(TextField),
          'music',
        );

        await tester.pump(const Duration(milliseconds: 300));

        await tester.enterText(
          find.byType(TextField),
          'm',
        );

        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();

        expect(songRepository.searchQueries, isEmpty);
        expect(albumRepository.searchQueries, isEmpty);

        expect(
          songBloc.state.searchStatus,
          SongStatus.initial,
        );

        expect(
          albumBloc.state.searchStatus,
          AlbumStatus.initial,
        );
      },
    );

    testWidgets(
      'should clear both search states when clear button is tapped',
          (tester) async {
        await pumpSearchPage(tester, songBloc, albumBloc);

        await tester.enterText(
          find.byType(TextField),
          'music',
        );

        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
        await tester.pump();

        expect(songRepository.searchQueries, ['music']);
        expect(albumRepository.searchQueries, ['music']);

        await tester.pumpAndSettle();

        final clearButton = find.byIcon(Icons.clear_rounded);

        expect(clearButton, findsOneWidget);

        await tester.tap(clearButton);
        await tester.pump();
        await tester.pump();

        expect(
          songBloc.state.searchStatus,
          SongStatus.initial,
        );

        expect(
          albumBloc.state.searchStatus,
          AlbumStatus.initial,
        );

        expect(songBloc.state.allSongList, isEmpty);
        expect(albumBloc.state.allAlbum, isEmpty);

        expect(
          find.byType(TextField),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'should cancel pending debounce when SearchPage is disposed',
          (tester) async {
        await pumpSearchPage(tester, songBloc, albumBloc);

        await tester.enterText(
          find.byType(TextField),
          'music',
        );

        await tester.pump(const Duration(milliseconds: 300));

        // Remove SearchPage from the widget tree.
        await tester.pumpWidget(
          const MaterialApp(
            home: SizedBox(),
          ),
        );

        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();

        expect(songRepository.searchQueries, isEmpty);
        expect(albumRepository.searchQueries, isEmpty);
      },
    );
  });
}




