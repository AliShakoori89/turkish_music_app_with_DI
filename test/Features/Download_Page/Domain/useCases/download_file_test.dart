import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Download_Page/Domain/repositories/download_repository.dart';
import 'package:ritim/Features/Download_Page/Domain/useCases/download_file.dart';

class FakeDownloadRepository implements DownloadRepository {
  String? receivedSongFile;
  String? receivedSongName;
  TargetPlatform? receivedPlatform;

  bool shouldThrow = false;

  @override
  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required TargetPlatform platform,
  }) async {
    receivedSongFile = songFile;
    receivedSongName = songName;
    receivedPlatform = platform;

    if (shouldThrow) {
      throw Exception('Download failed');
    }
  }
}

void main() {
  late FakeDownloadRepository repository;
  late DownloadFile useCase;

  setUp(() {
    repository = FakeDownloadRepository();
    useCase = DownloadFile(repository);
  });

  test('should forward download parameters to repository', () async {
    await useCase(
      songFile: 'https://example.com/song.mp3',
      songName: 'test_song',
      platform: TargetPlatform.android,
    );

    expect(
      repository.receivedSongFile,
      'https://example.com/song.mp3',
    );
    expect(repository.receivedSongName, 'test_song');
    expect(repository.receivedPlatform, TargetPlatform.android);
  });

  test('should propagate repository exception', () async {
    repository.shouldThrow = true;

    expect(
      () => useCase(
        songFile: 'https://example.com/song.mp3',
        songName: 'test_song',
        platform: TargetPlatform.android,
      ),
      throwsA(isA<Exception>()),
    );
  });
}
