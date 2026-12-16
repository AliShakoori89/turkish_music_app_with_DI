import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Download_Page/Domain/entities/download_platform.dart';
import 'package:ritim/Features/Download_Page/Data/dataSources/download_data_source.dart';
import 'package:ritim/Features/Download_Page/Data/dataSources/download_notification_service.dart';
import 'package:ritim/Features/Download_Page/Data/repositories/download_repository_impl.dart';

class FakeDownloadDataSource extends DownloadDataSource {
  FakeDownloadDataSource() : super(dio: Dio());

  bool shouldThrow = false;
  int callCount = 0;

  @override
  Future<void> downloadFile({
    required String songFile,
    required String songName,
    required DownloadPlatform platform,
  }) async {
    callCount++;

    if (shouldThrow) {
      throw Exception('Download failed');
    }
  }
}

class FakeDownloadNotificationService implements DownloadNotificationService {
  bool shouldThrow = false;
  int callCount = 0;

  @override
  Future<void> showDownloadComplete() async {
    callCount++;

    if (shouldThrow) {
      throw Exception('Notification failed');
    }
  }
}

void main() {
  late FakeDownloadDataSource dataSource;
  late FakeDownloadNotificationService notificationService;
  late DownloadRepositoryImpl repository;

  setUp(() {
    dataSource = FakeDownloadDataSource();
    notificationService = FakeDownloadNotificationService();

    repository = DownloadRepositoryImpl(
      dataSource: dataSource,
      notificationService: notificationService,
    );
  });

  const songFile = 'https://example.com/song.mp3';
  const songName = 'test_song';
  const platform = DownloadPlatform.android;

  group('DownloadRepositoryImpl', () {
    test('should download file and show notification on success', () async {
      await repository.downloadFile(
        songFile: songFile,
        songName: songName,
        platform: platform,
      );

      expect(dataSource.callCount, 1);
      expect(notificationService.callCount, 1);
    });

    test('should not show notification when download fails', () async {
      dataSource.shouldThrow = true;

      expect(
        () => repository.downloadFile(
          songFile: songFile,
          songName: songName,
          platform: platform,
        ),
        throwsA(isA<Exception>()),
      );

      await Future<void>.delayed(Duration.zero);

      expect(dataSource.callCount, 1);
      expect(notificationService.callCount, 0);
    });

    test('should propagate notification failure', () async {
      notificationService.shouldThrow = true;

      expect(
        () => repository.downloadFile(
          songFile: songFile,
          songName: songName,
          platform: platform,
        ),
        throwsA(isA<Exception>()),
      );

      await Future<void>.delayed(Duration.zero);

      expect(dataSource.callCount, 1);
      expect(notificationService.callCount, 1);
    });
  });
}
