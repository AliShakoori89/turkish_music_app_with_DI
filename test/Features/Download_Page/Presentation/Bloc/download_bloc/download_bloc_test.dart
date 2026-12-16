import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Download_Page/Domain/entities/download_platform.dart';
import 'package:ritim/Features/Download_Page/Domain/repositories/download_repository.dart';
import 'package:ritim/Features/Download_Page/Domain/useCases/download_file.dart';
import 'package:ritim/Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';
import 'package:ritim/Features/Download_Page/Presentation/Bloc/download_bloc/event.dart';
import 'package:ritim/Features/Download_Page/Presentation/Bloc/download_bloc/state.dart';

class FakeDownloadRepository implements DownloadRepository {
  bool shouldThrow = false;

  @override
  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required DownloadPlatform platform,
  }) async {
    if (shouldThrow) {
      throw Exception('Download failed');
    }
  }
}

void main() {
  late FakeDownloadRepository repository;
  late DownloadBloc bloc;

  setUp(() {
    repository = FakeDownloadRepository();
    bloc = DownloadBloc(DownloadFile(repository));
  });

  tearDown(() async {
    await bloc.close();
  });

  final event = DownloadFileEvent(
    songFilePath: 'https://example.com/song.mp3',
    songName: 'test_song',
    platform: DownloadPlatform.android,
  );

  group('DownloadBloc', () {
    test('initial state should be initial', () {
      expect(bloc.state.status, DownloadStatus.initial);
      expect(bloc.state.downloadComplete, false);
    });

    test('should emit loading then success when download succeeds', () async {
      final states = <DownloadStatus>[];

      final subscription = bloc.stream.listen(
        (state) => states.add(state.status),
      );

      bloc.add(event);

      await bloc.stream.firstWhere(
        (state) => state.status == DownloadStatus.success,
      );

      expect(
        states,
        [DownloadStatus.loading, DownloadStatus.success],
      );

      await subscription.cancel();
    });

    test('should emit loading then error when download fails', () async {
      repository.shouldThrow = true;

      final states = <DownloadStatus>[];

      final subscription = bloc.stream.listen(
        (state) => states.add(state.status),
      );

      bloc.add(event);

      await bloc.stream.firstWhere(
        (state) => state.status == DownloadStatus.error,
      );

      expect(
        states,
        [DownloadStatus.loading, DownloadStatus.error],
      );

      await subscription.cancel();
    });
  });
}
