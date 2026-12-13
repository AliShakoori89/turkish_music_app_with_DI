import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/New_Song_Page/Domain/entities/new_song_entity.dart';
import 'package:ritim/Features/New_Song_Page/Domain/repositories/new_song_repository.dart';
import 'package:ritim/Features/New_Song_Page/Domain/useCases/get_all_new_songs.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/event.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/state.dart';

class FakeNewSongRepository implements NewSongRepository {
  FakeNewSongRepository({
    this.songs = const [],
    this.error,
  });

  final List<NewSongEntity> songs;
  final Object? error;

  int getNewMusicCallCount = 0;
  int getAllNewMusicCallCount = 0;

  @override
  Future<List<NewSongEntity>> getNewMusic() async {
    getNewMusicCallCount++;
    if (error != null) throw error!;
    return songs;
  }

  @override
  Future<List<NewSongEntity>> getAllNewMusic() async {
    getAllNewMusicCallCount++;
    if (error != null) throw error!;
    return songs;
  }
}

void main() {
  group('NewSongBloc', () {
    late FakeNewSongRepository repository;
    late NewSongBloc bloc;

    tearDown(() async {
      await bloc.close();
    });

    test('has initial state', () {
      repository = FakeNewSongRepository();
      bloc = NewSongBloc(GetAllNewSongs(repository));

      expect(bloc.state.status, NewSongStatus.initial);
      expect(bloc.state.newSong, isEmpty);
      expect(bloc.state.allNewSong, isEmpty);
    });

    test('GetNewSongEvent emits loading and success states', () async {
      final songs = [
        NewSongEntity(id: 1, name: 'Song 1'),
        NewSongEntity(id: 2, name: 'Song 2'),
      ];

      repository = FakeNewSongRepository(songs: songs);
      bloc = NewSongBloc(GetAllNewSongs(repository));

      final emittedStates = <NewSongState>[];
      final subscription = bloc.stream.listen(emittedStates.add);

      final completion = bloc.stream.firstWhere(
        (state) => state.status == NewSongStatus.success,
      );

      bloc.add(GetNewSongEvent());

      final result = await completion;

      expect(
        emittedStates.map((state) => state.status),
        [NewSongStatus.loading, NewSongStatus.success],
      );
      expect(result.newSong, songs);
      expect(result.allNewSong, isEmpty);
      expect(repository.getAllNewMusicCallCount, 1);
      expect(repository.getNewMusicCallCount, 0);

      await subscription.cancel();
    });

    test('GetAllNewSongEvent emits loading and success states', () async {
      final songs = [
        NewSongEntity(id: 3, name: 'Song 3'),
        NewSongEntity(id: 2, name: 'Song 2'),
      ];

      repository = FakeNewSongRepository(songs: songs);
      bloc = NewSongBloc(GetAllNewSongs(repository));

      final emittedStates = <NewSongState>[];
      final subscription = bloc.stream.listen(emittedStates.add);

      final completion = bloc.stream.firstWhere(
        (state) => state.status == NewSongStatus.success,
      );

      bloc.add(GetAllNewSongEvent());

      final result = await completion;

      expect(
        emittedStates.map((state) => state.status),
        [NewSongStatus.loading, NewSongStatus.success],
      );
      expect(result.allNewSong, songs);
      expect(result.newSong, isEmpty);
      expect(repository.getAllNewMusicCallCount, 1);

      await subscription.cancel();
    });

    test('GetNewSongEvent emits error when use case throws', () async {
      repository = FakeNewSongRepository(
        error: Exception('Network error'),
      );

      bloc = NewSongBloc(GetAllNewSongs(repository));

      final emittedStates = <NewSongState>[];
      final subscription = bloc.stream.listen(emittedStates.add);

      final completion = bloc.stream.firstWhere(
        (state) => state.status == NewSongStatus.error,
      );

      bloc.add(GetNewSongEvent());

      await completion;

      expect(
        emittedStates.map((state) => state.status),
        [NewSongStatus.loading, NewSongStatus.error],
      );
      expect(repository.getAllNewMusicCallCount, 1);

      await subscription.cancel();
    });

    test('GetAllNewSongEvent emits error when use case throws', () async {
      repository = FakeNewSongRepository(
        error: Exception('Network error'),
      );

      bloc = NewSongBloc(GetAllNewSongs(repository));

      final emittedStates = <NewSongState>[];
      final subscription = bloc.stream.listen(emittedStates.add);

      final completion = bloc.stream.firstWhere(
        (state) => state.status == NewSongStatus.error,
      );

      bloc.add(GetAllNewSongEvent());

      await completion;

      expect(
        emittedStates.map((state) => state.status),
        [NewSongStatus.loading, NewSongStatus.error],
      );
      expect(repository.getAllNewMusicCallCount, 1);

      await subscription.cancel();
    });
  });
}
